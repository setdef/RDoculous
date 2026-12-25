# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: MIT-0

require_relative "test_helper"

class EnclosureTest < Minitest::Test
  # Each stays as written, since a browser closes what it opens.
  BALANCED = [
    "<p>One<br>two <img src=\"a/b.png\"></p>",
    "<ul><li>One<li>Two</ul>",
    "<div><b>One</div>two</b>",
    "<table><tr><td><div>One</div><tr><td>Two</table>",
    "<h1>One</h2>",
    "<p>One<p>Two</p>",
    "One</p>two</br>",
  ].freeze

  def test_keeps_html_that_stays_inside_the_text = BALANCED.each { assert_equal it, enclosed(it) }

  def test_ends_what_the_text_leaves_open_innermost_first = assert_equal "<div><details><a href=\"b\">c</a></details></div>", enclosed("<div><details><a href=\"b\">c")

  def test_ends_formatting_that_outlives_the_element_around_it = assert_equal "<div><b>One</div> two</b>", enclosed("<div><b>One</div> two")

  def test_removes_an_end_tag_that_would_end_an_element_around_the_text = assert_equal "One two", enclosed("One</div></MAIN > two</body>")

  def test_removes_an_end_tag_that_a_table_keeps_from_its_element = assert_equal "<div><table><tr><td>One</td></tr></table></div>", enclosed("<div><table><tr><td>One</div></td></tr></table>")

  def test_ends_a_table_from_inside_a_cell_that_holds_another = assert_equal "<table><td><table><td>One</table></td></table>", enclosed("<table><td><table><td>One</table>")

  def test_removes_the_end_of_a_row_from_a_table_inside_it = assert_equal "<table><tr><td><table>One</table></td></tr></table>", enclosed("<table><tr><td><table>One</tr>")

  # Each expectation holds what Chromium, Firefox, and WebKit have open after the
  # text, which fuzz tests against those browsers found.
  ENDED = {
    "<b><div>One</b>" => "<b><div>One</b></div>",
    "<strong><div><span><section></strong>" => "<strong><div><span><section></strong></section></div>",
    "<span><div>One</span>" => "<span><div>One</div></span>",
    "<ul><li><div>One<li>Two</div></ul>" => "<ul><li><div>One<li>Two</ul>",
    "<dl><dt><div>One<dd>Two</div></dl>" => "<dl><dt><div>One<dd>Two</dl>",
    "<li><i>One<ul></li>" => "<li><i>One<ul></ul></i></li>",
    "<dl><dd><div>One<dt>Two</div></dl>" => "<dl><dd><div>One<dt>Two</dl>",
    "<li><ol></li>" => "<li><ol></ol></li>",
    "<div><table></div>" => "<div><table></table></div>",
    "<li><section><li></section>" => "<li><section><li></section></li>",
    "<h1>One<h2>Two</h2><div></h1>" => "<h1>One<h2>Two</h2><div></div>",
    "<h1><div><h1>One</h1></div>" => "<h1><div><h1>One</h1></div></h1>",
    "<td><div></td>" => "<td><div></div>",
    "<table><tr><table></table><td><div></td>" => "<table><tr><table></table><td><div></div>",
    "<table><td><table><td>One</table></table>" => "<table><td><table><td>One</table></table>",
    "<div title=\"One\" title='></div>'>" => "<div title=\"One\" title='></div>'></div>",
    "<div title=\"One\" title=\"></div>\">" => "<div title=\"One\" title=\"></div>\"></div>",
    "<div title=\"One\" title = '></div>'>" => "<div title=\"One\" title = '></div>'></div>",
    "<div title=\"One\" title=abc=\"></div>\">" => "<div title=\"One\" title=abc=\"></div>\">",
    "<div =\"></div title=\">\"></div-x>" => "<div =\"></div title=\">\">",
  }.freeze

  def test_ends_what_a_browser_has_open_after_the_text = ENDED.each { |html, expected| assert_equal expected, enclosed(html) }

  def test_reads_an_end_tag_that_ends_nothing_as_no_text
    tag = RDoculous::GitHubMarkdown::Enclosure.tag("</div>", "/", "div")

    assert_equal "", tag.read(RDoculous::GitHubMarkdown::Enclosure::OpenElements.new)
  end

  private def enclosed(html) = RDoculous::GitHubMarkdown::Enclosure.around(html)
end
