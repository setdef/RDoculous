# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

require "rubocop/rake_task"
require_relative "project_files"

# A cop that raises RuboCop::Warning, as one with a setting it can't read
# does, stops checking that code, and RuboCop counts it only as a warning and
# exits 0. --raise-cop-error makes that, and every other error inside a cop,
# end the run with status 2.
#
# RuboCop reads every file under the project's folder, ignored ones too. The
# task hands it the project's files, and --only-recognized-file-types keeps those
# RuboCop reads as Ruby.
RuboCop::RakeTask.new do |task|
  task.options = %w[--raise-cop-error --only-recognized-file-types]
  task.patterns = ProjectFiles.matching
end

# Flog and Flay read the code that RDoculous runs: each Ruby file under lib/.
DESIGN_SOURCES = ProjectFiles.matching("lib/**/*.rb").freeze

# The highest Flog score a method may have: that of RDoculous' most complex
# method. Lower it whenever that method gets simpler; never raise it.
FLOG_LIMIT = 9.1

# The smallest mass of code that Flay compares. Lower it whenever no
# duplicate shows at a smaller mass; never raise it.
FLAY_MASS = 16

desc "Fail when Flog scores a method above #{FLOG_LIMIT}"
task :flog do
  require "flog"
  # RubyCritic 5.0.0 also passes continue: true, with which Flog skips a
  # file it can't parse, and so checks nothing there. Without it, Flog
  # raises.
  flog = Flog.new(methods: true)
  flog.flog(*DESIGN_SOURCES)
  scores = flog.totals.sort_by { |_, score| -score }
  complex = scores.select { |_, score| score.round(1) > FLOG_LIMIT }
  complex.each { |method, score| puts format("%.1f: %s %s", score, method, flog.method_locations[method]) }
  abort "Flog scores #{complex.size} method(s) above #{FLOG_LIMIT}" unless complex.empty?
  puts format("The most complex method, %s, scores %.1f", *scores.first)
end

desc "Fail when Flay finds the same code twice, at a mass of #{FLAY_MASS} or more"
task :flay do
  require "flay"
  flay = Flay.new(mass: FLAY_MASS)
  flay.process(*DESIGN_SOURCES)
  flay.report
  abort "Flay found duplicated code" unless flay.total.zero?
end

desc "Fail on every code smell Reek finds (.reek.yml)"
task :reek do
  require "reek"
  # Reek's command line skips a file whose name doesn't end in .rb, even
  # one named on it, so the task hands each file to Reek's examiner, as
  # RubyCritic does. The examiner raises on a file it can't read.
  configuration = Reek::Configuration::AppConfiguration.from_path(Pathname(".reek.yml"))
  location = Reek::Report::SingleLineLocationFormatter
  report = Reek::Report::TextReport.new(warning_formatter: Reek::Report::SimpleWarningFormatter.new(location_formatter: location))
  DESIGN_SOURCES.each { report.add_examiner(Reek::Examiner.new(Pathname(it), configuration:)) }
  report.show
  abort "Reek found code smells" if report.smells?
end

# RubyCritic runs in the rake process, as rbs does below, since the list of the
# files is longer than the command line that Windows allows. It
# fails when its score falls below minimum_score in .rubycritic.yml, and it
# reads no .rbs file, so sig/ isn't named.
desc "Fail when RubyCritic's score of the code falls below .rubycritic.yml's minimum"
task :rubycritic do
  require "rubycritic/cli/application"
  abort "RubyCritic failed" unless RubyCritic::Cli::Application.new(["--no-browser", *DESIGN_SOURCES]).execute.zero?
end

desc "Lint the shell scripts under bin/"
task :shellcheck do
  scripts = ProjectFiles.matching("bin/*").select { File.open(it, &:readline).match?(/\A#!.*\b(ba)?sh\b/) }
  sh "shellcheck", *scripts
end

# Each file in .config/alibi/ bans one way to switch a check off, and holds an
# alibi for each place the project keeps; alibi fails at a place without one.
#
# Alibi finds the project by running git in .config/alibi/. Git sets GIT_DIR
# for a commit hook in a linked worktree, and with GIT_DIR set and no
# GIT_WORK_TREE, git takes the folder it runs in as the top of the work tree,
# so alibi would check .config/alibi/ alone. The task unsets git's variables,
# and alibi then checks what it checks outside the hook. It reads each file's
# text from the work tree, never from the index being committed, so the
# hook's index has nothing to add.
desc "Fail at each place in .config/alibi/'s bans that has no alibi"
task :alibi do
  require_relative "git_local_variables"
  sh GitLocalVariables.unset, "alibi"
end

namespace :cutter do
  # Git sets GIT_DIR for a hook, as for alibi above.
  desc "Fail when cutter lint finds a problem in how the project calls Cutter"
  task :lint do
    require_relative "git_local_variables"
    sh GitLocalVariables.unset, "cutter", "lint"
  end
end

# mutation.yml runs it once a week. With a shard and a count of shards, as in
# `rake "pym[2,4]"`, which its jobs run, pym verifies only that shard's files of
# the scope (tasks/pym/shard.rb), since the whole scope could take too long for
# one job (docs/contributors/releasing.md).
desc "Fail when Poka-Yoke Mutation's miss rate is over andon in .config/pym/config.kdl"
task :pym, %i[shard shards] do |_, args|
  require_relative "pym/shard"
  scope = []
  if args.shard
    scope = PymShard.new(number: args.shard, count: args.shards).files(Dir[PymShard::SCOPE])
    # pym reads its whole scope from its settings when -s names no file.
    next puts "Shard #{args.shard} of #{args.shards} holds no file of #{PymShard::SCOPE}" if scope.empty?
  end
  # pym starts the project's Ruby and sets up the project's bundle itself, so
  # it runs outside the bundle that runs this task (its documentation:
  # "Run pym by name ... not through bundle exec"). By name alone, RubyGems
  # runs the newest release the Ruby has, so the first word asks it for the
  # release that mise.toml pins.
  release = ENV.fetch("RDOCULOUS_PYM_VERSION") { abort "mise.toml sets RDOCULOUS_PYM_VERSION: run rake under mise, as `mise x -- bundle exec rake pym`" }
  Bundler.with_unbundled_env { sh "pym", "_#{release}_", "verify", *(["-s", *scope] unless scope.empty?) }
end

namespace :rbs do
  desc "Validate the signatures in sig/"
  task :validate do
    # The libraries the Steepfile gives Steep, whose types sig/ names, but
    # ferro-usage_lib, which tasks/rbs/ stands in for.
    libraries = %w[cgi-escape delegate erb ferro-kdl fileutils open3 pathname prism psych strscan tmpdir uri].flat_map { ["-r", it] }
    signatures = ProjectFiles.matching("sig/**/*.rbs", "tasks/rbs/**/*.rbs").flat_map { ["-I", it] }
    require "rbs"
    require "rbs/cli"
    abort "rbs validate failed" unless RBS::CLI.new(stdout: $stdout, stderr: $stderr).run([*libraries, *signatures, "validate"]).zero?
  end
end

namespace :reuse do
  # reuse asks git which files it ignores once, as it starts, and lists the
  # folders after that, so a file that another check writes meanwhile would
  # fail it. It lints a copy of the project's files instead, from inside the
  # copy, so that it reports each file by its path in the project. reuse looks
  # for a repository above that folder, and the environment hides any from git.
  desc "Run the REUSE Tool to confirm REUSE compliance"
  task :lint do
    require "tmpdir"
    require_relative "git_local_variables"
    Dir.mktmpdir("rdoculous-reuse-") do |folder|
      ProjectFiles.copy_into(folder)
      sh({ **GitLocalVariables.unset, "GIT_CEILING_DIRECTORIES" => File.dirname(File.realpath(folder)) }, "reuse", "--root", ".", "lint", chdir: folder)
    end
  end
end
task(:reuse) { Rake::Task["reuse:lint"].invoke }

namespace :lint do
  task :safe_rdoc_coverage do
    sh "bundle", "exec", "rake", "rdoc:coverage"
  end
end

namespace :usage do
  desc "Lint the command-line spec, rdoculous.usage.kdl: any warning fails"
  task :lint do
    sh "usage", "lint", "--warnings-as-errors", "rdoculous.usage.kdl"
  end
end
