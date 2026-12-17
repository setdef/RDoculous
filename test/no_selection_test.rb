# frozen_string_literal: true

require_relative "test_helper"

class NoSelectionTest < Minitest::Test
  def test_admits_no_tag = assert_empty RDoculous::NoSelection::NONE.admitted(tags)

  def test_gives_no_tag_a_folder = assert_equal({}, RDoculous::NoSelection::NONE.folders(tags))

  private def tags = %w[v1.0.0 v1.1.0].map { RDoculous::Release::Tag.new(it) }
end
