# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

require "open3"

# Each check of the gate checks the project's files (project_files.rb) and
# writes only files that git ignores, so no check checks what another writes,
# and they can run in any order, and at once. Poka-Yoke Mutation runs the
# whole suite once for each mutant, which takes far longer, so `rake pym` runs
# apart from the gate, once a week (mutation.yml).

# The checks that run before every commit and every push, so they have to take
# under a minute.
# docs/contributors/releasing.md says what goes in which tier.
FAST_TIER = %w[test:unit rubocop flog flay reek rubycritic steep rbs:validate lint:safe_rdoc_coverage shellcheck usage:lint reuse:lint alibi cutter:lint].freeze

# The checks that GitHub runs after every push. test:ruby runs the unit tests
# again, because the coverage floor is over every test.
GATE = [*FAST_TIER, "test:ruby", "site"].freeze

# Each check runs in a rake of its own, and the output of that rake is printed
# whole once it ends, in the order of +checks+. Rake's multitask runs checks in
# threads of one process, whose output interleaves line by line.
def run_at_once(checks)
  runs = checks.to_h { |check| [check, Thread.new { Open3.capture2e(Gem.ruby, "-S", "rake", check) }] }
  failed = runs.reject do |check, run|
    output, status = run.value
    puts "rake #{check}", output
    status.success?
  end
  abort "The gate failed: #{failed.keys.join(%q(, ))}" unless failed.empty?
end

desc "Run every check of the gate at once, and fail when any fails"
task(:gate) { run_at_once(GATE) }

namespace :gate do
  desc "Run the fast tier of the gate, the static checks and the unit tests, before each commit and each push"
  task(:fast) { run_at_once(FAST_TIER) }
end
