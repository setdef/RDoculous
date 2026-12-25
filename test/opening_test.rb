# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: MIT-0

require_relative "test_helper"

class OpeningTest < Minitest::Test
  # A bar marks where the HTML under the title goes.
  TITLED = [
    "<h1 id=\"shop\">Shop<a href=\"#shop\"></a></h1>|\n<p>Sells tea.</p>",
    "\n<h1>\nThe <b>shop</b>\n</h1>|<h1>Tea</h1>",
    "<H1 ALIGN=\"center\">Shop</H1 >|<p>Sells tea.</p>",
    "<h1>Shop</h2>|<p>Sells tea.</p>",
    "<div align=\"center\"><p><a href=\"tea\"><img src=\"a/b.png\"></a> <br></p><h1>Shop</h1>|<p>Sells tea.</p></div>",
    "<picture><source srcset=\"a/b.png\"><img title=\"One\" title='>' src=\"a/b.png\"></picture><h1>Shop</h1>|",
    "<p><a name=\"top\"></a></p><h1>Shop</h1>|",
  ].freeze

  UNTITLED = [
    "",
    "<p>Sells tea.</p><h1>Shop</h1>",
    "<h2>Shop</h2><h1>Tea</h1>",
    "<p><a href=\"tea\">Tea</a></p><h1>Shop</h1>",
    "<table><tr><td><h1>Shop</h1></td></tr></table>",
    "<details><h1>Shop</h1></details>",
    "<a href=\"tea\"><h1>Shop</h1></a>",
    "<ul><li><h1>Shop</h1></li></ul>",
    "<hr><h1>Shop</h1>",
    "<h1>Shop<h2>Tea</h2></h1>",
  ].freeze

  def test_puts_html_right_after_the_title = TITLED.each { assert_equal it, opened(it.delete("|")) }

  def test_puts_html_before_a_text_that_opens_with_anything_else = UNTITLED.each { assert_equal "|#{it}", opened(it) }

  private def opened(html) = RDoculous::GitHubMarkdown::Opening.new(html:).before_the_rest("|")
end
