# frozen_string_literal: true

require_relative "test_helper"

class LinklessHtmlTest < Minitest::Test
  def test_gives_a_link_s_label_without_the_link = assert_equal "Using RDoc", html("# Using [RDoc](https://ruby.github.io/rdoc/)")

  def test_keeps_the_formatting_in_a_link_s_label = assert_equal "Using <em>RDoc</em> docs now", html("# Using [*RDoc* docs](https://example.com/rdoc.md) now")

  def test_gives_a_link_to_a_page_as_its_label = assert_equal "See Guide", html("# See [Guide](guide.md)")

  def test_keeps_the_formatting_outside_a_link = assert_equal "The <code>guide</code> to RDoc", html("# The `guide` to [RDoc](https://example.com)")

  def test_escapes_the_text_in_a_link_s_label = assert_equal "R&amp;D &lt;b&gt;", html("# [R&D <b>](https://example.com)")

  def test_gives_a_web_address_whole = assert_equal "See https://example.com/rdoc/ now", html("# See https://example.com/rdoc/ now")

  def test_gives_a_link_around_an_image_as_the_image_s_text = assert_equal "A logo Shop", html("# [![A logo](logo.png)](https://example.com) Shop")

  def test_leaves_a_heading_with_no_link_as_rdoc_renders_it = assert_equal "A <strong>plain</strong> one", html("# A **plain** one")

  private def html(markdown) = RDoc::Markdown.parse(markdown).table_of_contents.first.plain_html
end
