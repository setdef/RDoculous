# frozen_string_literal: true

require_relative "test_helper"

class AnchorsTest < Minitest::Test
  def test_keeps_underscores_as_github_does = assert_equal "ruby_embed_libruby_path", RDoc::Text.to_anchor("ruby_embed_libruby_path")

  def test_keeps_underscores_in_a_title_with_punctuation_and_spaces = assert_equal "max_retries-v2", RDoc::Text.to_anchor("Max_retries (v2)")

  def test_makes_a_title_github_style = assert_equal "a-patchs-header", RDoc::Text.to_anchor("A patch's header")

  def test_is_empty_when_nothing_is_left = assert_equal "", RDoc::Text.to_anchor("?!")
end
