# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

require "minitest/test_task"
require "shellwords"
require_relative "../project_files"

# Clear the default test task created by Minitest::TestTask if it exists
Rake::Task["test"].clear if Rake::Task.task_defined?("test")

desc "Run all tests"
task test: %w[test:ruby]

# The processes that share the tests, whatever the computer has. A few files
# take most of the time, and parallel_tests divides the files by size, so with
# fewer processes, one can get several of those and end long after the others.
TEST_PROCESSES = 8

namespace :test do
  # Ruby parses a test file before test/test_helper.rb loads, so a warning
  # Ruby prints while parsing one (an unused variable) would pass. These load
  # before every test file, so such a warning fails too.
  warnings_fail = %w[minitest minitest/error_on_warning]

  # The tests of the fast tier. The folders under test/ hold the tests that
  # reach outside the process.
  Minitest::TestTask.create(:unit) do |t|
    t.test_globs = ProjectFiles.matching("test/*_test.rb")
    t.test_prelude = [*warnings_fail, "./test/support/unit_tests"].map { %(require "#{it}") }.join("; ")
  end

  desc "Run all Ruby tests, in #{TEST_PROCESSES} processes, with the coverage floor over them all"
  task :ruby do
    # SimpleCov adds up all the coverage in this file, an earlier run's too.
    rm_f "coverage/.resultset.json"
    # Ruby loads these before the ones in RUBYOPT, so Bundler comes first.
    preloaded = ["bundler/setup", *warnings_fail, "./test/support/coverage_floor"].map { "-r#{it}" }
    ENV["PARALLEL_TESTS_EXECUTABLE"] = Shellwords.join(["ruby", "-w", *preloaded])
    # parallel_test runs in the rake process, since the list of the files can be
    # longer than the command line that Windows allows. It ends the process with
    # a failure when a test fails.
    require "parallel_tests"
    require "parallel_tests/cli"
    ParallelTests::CLI.new.run(["--type", "test", "-n", TEST_PROCESSES.to_s, "--serialize-stdout", "--combine-stderr", "--verbose-rerun-command", *ProjectFiles.matching("test/**/*_test.rb")])
  end
end
