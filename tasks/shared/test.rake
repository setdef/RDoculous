# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

require "minitest/test_task"

# Clear the default test task created by Minitest::TestTask if it exists
Rake::Task["test"].clear if Rake::Task.task_defined?("test")

desc "Run all tests"
task test: %w[test:ruby]

namespace :test do
  # Ruby parses a test file before test/test_helper.rb loads, so a warning
  # Ruby prints while parsing one (an unused variable) would pass. A prelude
  # runs before every test file loads, so such a warning fails too.
  warnings_fail = %(require "minitest"; require "minitest/error_on_warning")

  # Create a specific Minitest task for Ruby core tests
  Minitest::TestTask.create(:core) do |t|
    t.test_globs = ["test/**/*_test.rb"]
    t.test_prelude = %(#{warnings_fail}; require "./test/support/coverage_floor")
  end

  # The tests of the fast tier. The folders under test/ hold the tests that
  # reach outside the process.
  Minitest::TestTask.create(:unit) do |t|
    t.test_globs = ["test/*_test.rb"]
    t.test_prelude = %(#{warnings_fail}; require "./test/support/unit_tests")
  end

  desc "Run all Ruby tests"
  task ruby: ["test:core"]
end
