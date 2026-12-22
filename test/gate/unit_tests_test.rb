# frozen_string_literal: true

require "open3"
require_relative "../test_helper"

# `rake test:unit`, in the fast tier of the gate, runs the tests directly in
# test/ with test/support/unit_tests.rb loaded. A slow test in the wrong folder
# passes in every other run, so nothing else would find it.
class UnitTestsTest < Minitest::Test
  UNIT_TESTS = File.expand_path("../support/unit_tests.rb", __dir__)

  CALLS = {
    "File.read" => "File.read(__FILE__)",
    "File.write" => "File.write(File::NULL, '')",
    "Dir.mktmpdir" => "Dir.mktmpdir {}",
    "Process.spawn" => "Process.spawn('git')",
    "IO.popen" => "IO.popen('git', &:read)",
    "Thread.new" => "Thread.new {}.join",
    "TCPSocket.new" => "TCPSocket.new('127.0.0.1', 1)",
  }.freeze

  def test_fails_a_test_that_uses_a_file_a_process_a_thread_or_a_socket
    output, = run_tests(CALLS.values)

    assert_includes output, "#{CALLS.size} runs, 0 assertions, 0 failures, #{CALLS.size} errors"
    CALLS.each_key { assert_includes output, "A unit test can't call #{it}. Move this test to test/integration/." }
  end

  def test_passes_a_test_that_uses_none_of_them
    output, status = run_tests(["assert_equal 2, [1, 1].sum"])

    assert_predicate status, :success?, output
  end

  def test_leaves_a_failure_its_diff
    output, = run_tests([%(assert_equal "a\\nb\\n", "a\\nc\\n")])

    assert_includes output, "1 failures, 0 errors"
  end

  private def run_tests(bodies)
    tests = bodies.each_with_index.map { |body, index| "def test_#{index} = begin\n#{body}\nend\n" }.join
    script = %(require "minitest/autorun"; require "socket"; require "tmpdir"; require ARGV.shift; class Sample < Minitest::Test\n#{tests}end)
    Open3.capture2e(Gem.ruby, "-e", script, UNIT_TESTS)
  end
end
