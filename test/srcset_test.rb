# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: MIT-0

require_relative "test_helper"

class SrcsetTest < Minitest::Test
  def test_lists_the_urls_without_their_descriptors = assert_equal %w[a.png b.png c.png], srcset("a.png 1x, b.png 480w, c.png 1.25x").urls

  def test_lists_the_urls_of_images_with_no_descriptors = assert_equal %w[a.png b.png], srcset("a.png, b.png").urls

  def test_takes_a_url_that_ends_like_a_descriptor_for_a_url = assert_equal %w[img/hero2x img/a-1.5x], srcset("img/hero2x, img/a-1.5x").urls

  def test_takes_a_url_that_starts_like_a_descriptor_for_a_url = assert_equal %w[2x.png 480w.png], srcset("2x.png, 480w.png").urls

  def test_gives_each_url_to_the_block_and_keeps_the_rest = assert_equal "<a.png> 1x, <b.png> 1.25x,  <c.png>", srcset("a.png 1x, b.png 1.25x,  c.png").map_urls { "<#{it}>" }

  def test_keeps_the_comma_after_a_url = assert_equal "<a.png>, <b.png>", srcset("a.png, b.png").map_urls { "<#{it}>" }

  def test_keeps_a_descriptor_as_written = assert_equal "<a.png> 480w, <b.png> 2x", srcset("a.png 480w, b.png 2x").map_urls { "<#{it}>" }

  def test_keeps_a_descriptor_that_ends_with_a_comma_whatever_the_block_gives = assert_equal "X 2x,", srcset("a.png 2x,").map_urls { "X" }

  def test_lists_the_urls_of_images_with_no_space_after_the_comma = assert_equal %w[a.png b.png c.png], srcset("a.png 1x,b.png 2x,c.png 3x").urls

  def test_takes_a_comma_inside_a_url_for_a_part_of_it = assert_equal %w[a,b.png data:image/png;base64,AA== c.png], srcset("a,b.png 1x, data:image/png;base64,AA== 2x, c.png").urls

  def test_leaves_out_every_descriptor_that_a_browser_reads = assert_equal %w[a.png b.png c.png d.png], srcset("a.png 100w 50h, b.png .5x, c.png 1e3x, d.png later(1, 2)").urls

  def test_leaves_out_spaces_and_commas_around_an_image = assert_equal %w[a.png b.png], srcset(" ,a.png ,, b.png,, ").urls

  def test_gives_the_block_each_url_with_no_space_after_the_comma_and_keeps_the_rest = assert_equal " <a.png> 1x,<b.png> 2x", srcset(" a.png 1x,b.png 2x").map_urls { "<#{it}>" }

  private def srcset(text) = RDoculous::HtmlPage::Srcset.new(text:)
end
