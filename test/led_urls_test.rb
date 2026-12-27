# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: MIT-0

require_relative "test_helper"

class LedUrlsTest < Minitest::Test
  def test_gives_the_url_of_a_link_and_of_an_image_to_the_block = assert_equal %(<a href="up:/a"><img src="up:b.png"></a>), led(%(<a href="/a"><img src="b.png"></a>))

  def test_gives_each_url_of_a_tag_to_the_block = assert_equal %(<img src="up:a.png" longdesc="up:a.txt">), led(%(<img src="a.png" longdesc="a.txt">))

  def test_gives_the_source_of_a_quote_to_the_block = assert_equal %(<q cite="up:source.html">Quote</q>), led(%(<q cite="source.html">Quote</q>))

  def test_gives_each_url_of_a_srcset_to_the_block = assert_equal %(<source srcset="up:a.png 1x, up:b.png 2x">), led(%(<source srcset="a.png 1x, b.png 2x">))

  def test_gives_the_block_a_url_with_its_character_references_unread = assert_equal %(<a href="up:x?a=1&amp;b=2">x</a>), led(%(<a href="x?a=1&amp;b=2">x</a>))

  def test_leaves_the_rest_of_the_html_as_written = [%(<p align='center'>One &amp; two</P>\n), "<!-- /a -->", "</div>", "<details>", ""].each { assert_equal it, led(it) }

  def test_reads_a_tag_whose_element_doesn_t_end = assert_equal %(<a href="up:x">), led(%(<a href="x">))

  private def led(html) = RDoculous::HtmlPage::LedUrls.in(html) { "up:#{it}" }
end
