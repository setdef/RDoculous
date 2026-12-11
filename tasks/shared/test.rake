# frozen_string_literal: true

require "minitest/test_task"

# Clear the default test task created by Minitest::TestTask if it exists
Rake::Task["test"].clear if Rake::Task.task_defined?("test")

desc "Run all tests"
task test: %w[test:ruby]

namespace :test do
  # Create a specific Minitest task for Ruby core tests
  Minitest::TestTask.create(:core) do |t|
    t.test_globs = ["test/**/*_test.rb"]
    # Ruby parses a test file before test/test_helper.rb loads, so a warning
    # Ruby prints while parsing one (an unused variable) would pass. The
    # prelude runs before every test file loads, so such a warning fails too.
    t.test_prelude = %(require "minitest"; require "minitest/error_on_warning")
  end

  desc "Run all Ruby tests"
  task ruby: ["test:core"]
end
