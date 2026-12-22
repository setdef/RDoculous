# frozen_string_literal: true

require_relative "../test_helper"
require_relative "../support/repository"

class HeadTest < Minitest::Test
  def setup = @repository = Repository.new.write("README.md" => "# One\n").commit

  def teardown = @repository.delete

  def test_keeps_to_the_commit_that_it_led_to_first
    commit = @repository.git("rev-parse", "HEAD").chomp
    first = head.id
    @repository.commit

    assert_equal [commit, commit], [first, head.id]
  end

  private def head = @head ||= RDoculous::Head.new(RDoculous::Git.new(@repository.root))
end
