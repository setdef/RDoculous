# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: MIT-0

require_relative "test_helper"

class UnderTitleTest < Minitest::Test
  LINK = '<a href="notes_rdoc.md">Read</a>'

  def test_puts_html_right_after_the_title_of_an_rdoc_page = assert_match %r{\A\s*<span[^>]*></span>\n<h1 id="notes">.*</h1>\n#{LINK}\n<p>One.</p>\n\z}, opened("= Notes\n\nOne.\n")

  def test_puts_html_before_a_text_that_opens_with_a_paragraph = assert_operator opened("One.\n\n= Notes\n"), :start_with?, "#{LINK}\n<p>One.</p>"

  def test_puts_html_before_a_text_that_opens_with_a_smaller_heading = assert_operator opened("== Notes\n"), :start_with?, LINK

  def test_puts_html_before_no_text = assert_equal LINK, opened("")

  def test_puts_html_in_one_place_of_a_text_with_two_titles = assert_equal 1, opened("= Notes\n\n= More\n").scan(LINK).size

  def test_puts_html_under_the_title_of_a_markdown_page = assert_match %r{\A<a [^>]*></a>\n<h1 [^>]*>Notes<a [^>]*></a></h1>#{LINK}\n<p>One.</p>}, opened("# Notes\n\nOne.\n", name: "notes.md")

  def test_leaves_the_next_text_alone = assert_equal page("One.\n").description, page("One.\n").tap { it.with_under_title(LINK).description }.description

  def test_notes_no_link_in_the_html = %w[notes.rdoc notes.md].each { |name| assert_empty page("One.\n", name:).with_under_title(LINK).tap(&:description).store.page_notes.links, name }

  private def opened(text, name: "notes.rdoc") = page(text, name:).with_under_title(LINK).description

  private def page(text, name: "notes.rdoc")
    store = RDoc::Store.new(RDoc::Options.new)
    RDoc::Parser.for(store.add_file(name), text, store.options, RDoc::Stats.new(store, 1, 0)).scan
  end
end
