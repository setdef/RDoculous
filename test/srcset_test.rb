# frozen_string_literal: true

require_relative "test_helper"

class SrcsetTest < Minitest::Test
  def test_lists_the_urls_without_their_descriptors = assert_equal %w[a.png b.png c.png], srcset("a.png 1x, b.png 480w, c.png 1.25x").urls

  def test_lists_the_urls_of_images_with_no_descriptors = assert_equal %w[a.png b.png], srcset("a.png, b.png").urls

  def test_takes_a_url_that_ends_like_a_descriptor_for_a_url = assert_equal %w[img/hero2x img/a-1.5x], srcset("img/hero2x, img/a-1.5x").urls

  def test_takes_a_url_that_starts_like_a_descriptor_for_a_url = assert_equal %w[2x.png 480w.png], srcset("2x.png, 480w.png").urls

  private def srcset(text) = RDoculous::HtmlPage::Srcset.new(text:)
end
