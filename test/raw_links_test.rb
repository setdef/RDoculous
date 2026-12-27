# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: MIT-0

require_relative "test_helper"
require_relative "support/parts"

class RawLinksTest < Minitest::Test
  def test_notes_an_image_a_raw_html_block_shows = assert_equal %w[doc/images/logo.png], linked(%(<p align="center"><img src="images/logo.png" alt="Shop"></p>\n))

  def test_notes_a_file_a_raw_html_block_links_to = assert_equal %w[doc/data.csv], linked(%(<p><a href="data.csv">the prices</a></p>\n))

  def test_notes_every_file_of_a_raw_html_block = assert_equal %w[doc/a.png doc/b.csv], linked(%(<div><img src="a.png"><a href='b.csv'>b</a></div>\n))

  def test_notes_the_files_the_longer_description_of_an_image_and_the_source_of_a_quote_name = assert_equal %w[doc/logo.png doc/logo.txt doc/source.html], linked(%(<p><img src="logo.png" longdesc="logo.txt"><q cite="source.html">Q</q></p>\n))

  def test_notes_a_file_that_with_files_gives_a_page_since_the_block_s_url_stays_on_the_file
    store = RDoc::Store.new(RDoc::Options.new).tap { it.options.place(Parts.scripts) }
    store.add_file("demos/app.js", parser: RDoculous::Listing)
    RDoc::Markup::ToHtmlCrossref.new("doc/guide_md.html", store.add_file("doc/guide.md")).convert(RDoc::Markdown.parse(%(<p><a href="../demos/app.js">the app</a></p>\n)))

    assert_equal %w[demos/app.js], store.linked_files.to_a
  end

  def test_reads_the_escapes_of_a_raw_html_block_s_attribute = assert_equal ["doc/a&b.png"], linked(%(<p><img src="a&amp;b.png"></p>\n))

  def test_leaves_out_what_a_raw_html_block_links_to_that_leads_to_no_file_to_copy = assert_equal %w[doc/logo.png], linked(%(<p><img src="logo.png"> <a href="https://example.com/a.png">web</a> <a href="#install">here</a> <a href="tour.md">the tour</a> <img src="../../secret.png"></p>\n))

  def test_notes_no_file_of_a_raw_html_block_that_a_browser_could_read_in_more_than_one_way = assert_equal %w[doc/b.png], linked(%(<div><img src="a.png"><frameset><script>1</script></div>\n\n<p><img src="b.png"></p>\n))

  def test_reads_a_tag_that_continues_in_the_next_part_of_a_raw_block
    store = RDoc::Store.new(RDoc::Options.new)
    formatter = RDoc::Markup::ToHtmlCrossref.new("doc/guide_md.html", store.add_file("doc/guide.md"))
    formatter.start_accepting
    formatter.accept_raw(RDoc::Markup::Raw.new("<p><img", %(src="logo.png"></p>)))

    assert_equal %w[doc/logo.png], store.linked_files.to_a
  end

  private def linked(text)
    store = RDoc::Store.new(RDoc::Options.new)
    page = store.add_file("doc/guide.md")
    store.add_file("doc/tour.md", parser: RDoc::Parser::Simple)
    RDoc::Markup::ToHtmlCrossref.new("doc/guide_md.html", page).convert(RDoc::Markdown.parse(text))
    store.linked_files.to_a
  end
end
