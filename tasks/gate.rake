# frozen_string_literal: true

require "open3"

# The checks of the gate, which runs before every commit and push, so it stays
# about a minute long. Each reads the tree and writes only what no other check
# reads, so they can run in any order, and at once. Poka-Yoke Mutation runs the
# whole suite once for each mutant, which takes far longer, so `rake pym` runs
# apart from the gate, after the work it checks.
GATE = %w[test:ruby rubocop flog flay reek rubycritic steep rbs:validate lint:safe_rdoc_coverage shellcheck usage:lint usage:reference reuse:lint site].freeze

desc "Run every check of the gate at once, and fail when any fails"
task :gate do
  # Each check runs in a rake of its own, and the gate prints that rake's
  # output whole once it ends, in the order of GATE. Rake's multitask runs
  # checks in threads of one process, whose output interleaves line by line.
  runs = GATE.to_h { |check| [check, Thread.new { Open3.capture2e(Gem.ruby, "-S", "rake", check) }] }
  failed = runs.reject do |check, run|
    output, status = run.value
    puts "rake #{check}", output
    status.success?
  end
  abort "The gate failed: #{failed.keys.join(%q(, ))}" unless failed.empty?
end
