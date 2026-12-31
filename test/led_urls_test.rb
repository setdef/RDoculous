# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: MIT-0

require_relative "test_helper"

class LedUrlsTest < Minitest::Test
  def test_gives_the_url_of_a_link_and_of_an_image_to_the_block = assert_equal %(<a href="up:/a"><img src="up:b.png"></a>), led(%(<a href="/a"><img src="b.png"></a>))

  def test_gives_each_url_of_a_tag_to_the_block = assert_equal %(<img src="up:a.png" longdesc="up:a.txt">), led(%(<img src="a.png" longdesc="a.txt">))

  def test_gives_the_source_of_a_quote_to_the_block = assert_equal %(<q cite="up:source.html">Quote</q>), led(%(<q cite="source.html">Quote</q>))

  def test_gives_each_url_of_a_srcset_to_the_block = assert_equal %(<source srcset="up:a.png 1x, up:b.png 2x">), led(%(<source srcset="a.png 1x, b.png 2x">))

  def test_gives_the_block_a_url_as_the_browser_reads_it_and_escapes_what_it_returns
    given = []

    assert_equal %(<a href="up:x?a=1&amp;b=2">x</a>), RDoculous::HtmlPage::LedUrls.in(%(<a href="x?a=1&amp;b=2">x</a>)) { "up:#{it.tap { |url| given << url }}" }
    assert_equal %w[x?a=1&b=2], given
  end

  def test_gives_the_block_a_url_without_the_spaces_and_line_breaks_that_a_browser_ignores = assert_equal %(<a href="up:a b.html"><img src="up:logo.png"></a>), led(%(<a href=" a b.html\n"><img src="\n  logo.png "></a>))

  def test_gives_the_block_the_name_of_the_attribute = assert_equal %(<a href="href:a"><img src="src:b.png"></a>), RDoculous::HtmlPage::LedUrls.in(%(<a href="a"><img src="b.png"></a>)) { |url, attribute| "#{attribute}:#{url}" }

  def test_leaves_a_url_as_written_when_the_block_returns_it = assert_equal %(<a href='x?a=1&b=2'>x</a>), RDoculous::HtmlPage::LedUrls.in(%(<a href='x?a=1&b=2'>x</a>)) { it }.tr('"', "'")

  def test_leaves_a_url_that_a_page_would_lose_as_written = assert_equal %(<link href="a.css"><p src="b.png">x</p>), led(%(<link href="a.css"><p src="b.png">x</p>))

  def test_leaves_the_alternative_text_of_an_image_as_written = assert_equal %(<img src="up:b.png" alt="b.png">), led(%(<img src="b.png" alt="b.png">))

  def test_leaves_the_rest_of_the_html_as_written = [%(<p align='center'>One &amp; two</P>\n), "<!-- /a -->", "</div>", "<details>", ""].each { assert_equal it, led(it) }

  def test_reads_a_tag_whose_element_doesn_t_end = assert_equal %(<a href="up:x">), led(%(<a href="x">))

  private def led(html) = RDoculous::HtmlPage::LedUrls.in(html) { "up:#{it}" }
end
