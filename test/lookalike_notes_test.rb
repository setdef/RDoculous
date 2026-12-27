# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: MIT-0

require_relative "test_helper"

class LookalikeNotesTest < Minitest::Test
  def test_notes_the_text_of_a_word_with_code_in_brackets_as_its_author_wrote_it = assert_equal ["Shop.html: row[i]", "Shop.html: ENV['PORT']", "Shop.html: x[a[0]]"], notes("Reads row[i], ENV['PORT'], and x[a\\[0\\]].")

  def test_notes_a_word_with_an_address_in_brackets_as_a_link = assert_equal ["Shop.html links to gone.html, which leads nowhere"], notes("See this[gone.html].")

  def test_notes_the_text_in_braces_as_a_link_whatever_the_brackets_hold = assert_equal ["Shop.html: row[i]", "Shop.html links to i, which leads nowhere"], notes("See {row}[i], not row[i].")

  def test_notes_a_link_after_such_a_text_as_a_link = assert_equal ["Shop.html: row[i]", "Shop.html links to gone.html, which leads nowhere"], notes("Reads <b>row[i]</b> and link:gone.html")

  def test_notes_an_address_without_a_scheme_in_the_text = assert_equal ["Shop.html: www.example.com/?a=1&b=2"], notes("Such as www.example.com/?a=1&b=2")

  def test_notes_an_address_without_a_scheme_that_someone_gave_a_link_as_a_link = assert_equal ["Shop.html links to www.example.com, which leads nowhere"], notes("See {the example}[www.example.com] and this[www.example.com].")

  def test_tells_the_two_apart_in_a_comment_in_markdown = assert_equal ["Shop.html: row[i]", "Shop.html links to i, which leads nowhere"], notes("Reads row[i], and see [the row](i).", RDoc::Markdown)

  def test_leaves_the_html_as_rdoc_writes_it = assert_equal %(\n<p>Reads <a href="i">row</a>, <code>row[i]</code>, and <strong><a href="1">a</a></strong>.</p>\n), formatter.convert(RDoc::Markup.parse("Reads row[i], <tt>row[i]</tt>, and <b>a[1]</b>."))

  private def notes(text, markup = RDoc::Markup) = formatter.tap { it.convert(markup.parse(text)) }.context.store.page_notes.then { [*it.lookalikes, *it.links] }.map(&:to_s)

  private def formatter = RDoc::Store.new(RDoc::Options.new).then { RDoc::Markup::ToHtmlCrossref.new("Shop.html", it.add_file("lib/shop.rb").add_class(RDoc::NormalClass, "Shop")) }
end
