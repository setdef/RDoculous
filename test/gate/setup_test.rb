# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

require "open3"
require "rubygems/package"
require "tmpdir"
require_relative "../test_helper"
require_relative "../support/repository"

class SetupTest < Minitest::Test
  ROOT = File.expand_path("../..", __dir__)

  def setup
    @bin = Dir.mktmpdir("rdoculous-setup-test-")
    # Keeps bin/setup from installing tools and changing the checkout's Git
    # hooks.
    stub("mise", %(echo "$*" >> "#{@bin}/mise.log"\n))
  end

  def teardown = FileUtils.rm_rf(@bin)

  def test_installs_what_mise_toml_pins
    _, status = setup_with

    assert_predicate status, :success?
    assert_includes mise_calls, "install"
  end

  # Bundler finds the changed gems only once they are in vendor/cache/, and
  # without --no-cache it would copy every other gem there too.
  def test_makes_the_changed_gems_then_installs_the_bundle_without_copying_it
    setup_with

    calls = mise_calls
    assert_operator calls.index("x -- ruby tasks/patched_gems/patched_gems.rb"), :<, calls.index("x -- bundle install --no-cache")
  end

  def test_installs_pre_commit_with_pip
    setup_with

    assert_match(/pre-commit==\d+\.\d+\.\d+/, mise_calls.grep(/\Ax -- pip install /).join(" "))
  end

  def test_installs_the_gem_of_poka_yoke_mutation_with_the_ruby_of_mise
    setup_with

    call = mise_calls.join("\n")
    assert_match(/^x -- bash -c /, call)
    assert_includes call, "Gem::GemRunner.new.run(ARGV)"
    assert_includes call, "install --local --no-document"
  end

  def test_fails_where_poka_yoke_mutation_has_no_gem
    run_installs_in_place
    output, status = setup_with

    refute_predicate status, :success?
    assert_includes output, "Poka-Yoke Mutation has no gem for the platform"
  end

  def test_installs_the_gem_once
    run_installs_in_place
    gem_file = build_gem("pym", "0.2.0")
    # The test run's RUBYOPT loads Bundler, which can't find the project's gems
    # in the empty GEM_HOME.
    environment = {
      "RDOCULOUS_PYM_GEM" => gem_file,
      "GEM_HOME" => @bin,
      "GEM_PATH" => @bin,
      "RUBYOPT" => nil,
      "RUBYLIB" => nil,
    }

    output, status = setup_with(environment)
    assert_predicate status, :success?, output
    installed = File.join(@bin, "specifications", "pym-0.2.0.gemspec")
    assert_path_exists installed
    stamp = File.mtime(installed)
    sleep 0.05

    assert_predicate setup_with(environment).last, :success?
    assert_equal stamp, File.mtime(installed)
  end

  HOOKS = %w[pre-commit pre-push].freeze

  def test_installs_pre_commit_s_hooks_and_installs_them_again = in_repository do |repository, folder|
    2.times do
      output, status = setup_with(folder: repository.root)

      assert_predicate status, :success?, output
      assert_equal HOOKS.size, output.scan("pre-commit installed at").size, output
      assert_equal HOOKS, hooks_in(folder)
    end
  end

  HOOKS.each do |hook|
    define_method(:"test_leaves_a_#{hook.tr('-', '_')}_hook_that_pre_commit_didn_t_write_as_it_is_and_says_so") do
      in_repository do |repository, folder|
        File.write(File.join(folder, hook), "#!/bin/sh\n")
        output, status = setup_with(folder: repository.root)

        assert_predicate status, :success?, output
        assert_includes output, "hooks/#{hook} isn't pre-commit's, so it stays, and pre-commit's is not installed."
        assert_equal "#!/bin/sh\n", File.read(File.join(folder, hook))
        assert_equal HOOKS, hooks_in(folder)
      end
    end
  end

  def test_installs_no_hook_where_git_reads_hooks_from_another_folder = in_repository do |repository, folder|
    repository.git("config", "core.hooksPath", "hooks")
    output, status = setup_with(folder: repository.root)

    assert_predicate status, :success?, output
    assert_includes output, "core.hooksPath is hooks, so pre-commit's hooks are not installed."
    assert_empty hooks_in(folder)
  end

  # Yields a repository for bin/setup to run in, with a mise that runs only
  # pre-commit, and the path of the repository's folder of hooks.
  private def in_repository
    stub("mise", %([ "$3" != pre-commit ] || { shift 2; "$@"; }\n))
    repository = Repository.new
    folder = File.join(repository.root, ".git/hooks")
    FileUtils.mkdir_p(folder)
    yield repository, folder
  ensure
    repository&.delete
  end

  # git init can put samples of hooks there.
  private def hooks_in(folder) = Dir.children(folder).grep_v(/\.sample\z/).sort

  private def mise_calls = File.readlines(File.join(@bin, "mise.log"), chomp: true)

  private def stub(name, script)
    path = File.join(@bin, name)
    File.write(path, "#!/bin/sh\n#{script}")
    File.chmod(0o755, path)
  end

  private def run_installs_in_place
    stub("mise", <<~SH)
      echo "$*" >> "#{@bin}/mise.log"
      if [ "$1 $3 $4" = "x bash -c" ]; then
        shift 2
        "$@"
      fi
    SH
  end

  private def build_gem(name, version)
    spec = Gem::Specification.new do |it|
      it.name = name
      it.version = version
      it.summary = "A gem that stands in for #{name}"
      it.authors = ["RDoculous"]
    end
    gem_file = File.join(@bin, name)
    Gem::DefaultUserInteraction.use_ui(Gem::SilentUI.new) { Gem::Package.build(spec, true, false, gem_file) }
    gem_file
  end

  private def setup_with(extra = {}, folder: ROOT)
    # mise sets RDOCULOUS_PYM_GEM in the environment of the test run.
    environment = { "PATH" => "#{@bin}#{File::PATH_SEPARATOR}#{ENV.fetch('PATH')}", "RDOCULOUS_PYM_GEM" => nil, "PRE_COMMIT_HOME" => @bin }.merge(Repository::ENV_FOR_GIT, extra)
    Open3.capture2e(environment, "bash", File.join(ROOT, "bin/setup"), chdir: folder)
  end
end
