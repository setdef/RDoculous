# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: MIT-0

require_relative "test_helper"
require_relative "support/parts"

class FileLinksTest < Minitest::Test
  PAGES = %w[doc/tour.md doc/faq.rdoc].freeze

  def test_notes_an_image_a_page_shows = assert_equal %w[doc/images/chart.png], linked("![A chart](images/chart.png)\n")

  def test_notes_a_file_a_page_links_to = assert_equal %w[doc/data.csv], linked("[the prices](data.csv)\n")

  def test_notes_an_image_inside_a_link = assert_equal %w[examples/chart.png], linked("[![A chart](../examples/chart.png)](tour.md)\n")

  def test_notes_a_file_whose_name_rdoc_escapes = assert_equal ["doc/a&b's.png"], linked("[the chart](a&b's.png)\n")

  def test_leaves_out_a_file_given_with_rdoc_s_link_scheme = assert_empty linked("See link:doc/notes.txt.\n", markup: :rdoc)

  def test_notes_each_file_once = assert_equal %w[doc/chart.png], linked("![A chart](chart.png) and ![the same chart](./chart.png)\n")

  def test_notes_a_ruby_file_or_a_signature_without_a_listing = assert_equal %w[examples/app.rb lib/shop.rb sig/shop.rbs], linked("[the app](../examples/app.rb), [the shop](../lib/shop.rb), and [its types](../sig/shop.rbs)\n").sort

  def test_leaves_out_a_file_the_run_writes_a_page_of = assert_empty linked("[the tour](tour.md) and [the FAQ](faq.rdoc)\n")

  def test_notes_a_markdown_file_the_run_writes_no_page_of = assert_equal %w[test/README.md doc/tour.MD], linked("[the tests](../test/README.md) and [the tour](tour.MD)\n")

  def test_leaves_out_a_file_with_a_listing = assert_empty linked("[the app](../demos/app.js)\n", part: Parts.scripts, pages: { "demos/app.js" => RDoculous::Listing })

  def test_notes_an_image_that_has_a_listing_as_well = assert_equal %w[demos/chart.svg demos/logo.svg], linked("![A chart](../demos/chart.svg)\n\n<p><img src=\"../demos/logo.svg\"></p>\n", part: Parts.scripts(".svg"), pages: %w[demos/chart.svg demos/logo.svg].to_h { [it, RDoculous::Listing] }).sort

  def test_notes_an_image_in_rdoc_s_markup_that_has_a_listing_as_well = assert_equal %w[demos/chart.svg], linked("rdoc-image:../demos/chart.svg", markup: :rdoc, part: Parts.scripts(".svg"), pages: { "demos/chart.svg" => RDoculous::Listing })

  def test_leaves_out_a_link_off_the_version = assert_empty linked("[the web](https://example.com/a.png) and ![a secret](../../secret.png)\n")

  def test_leaves_out_a_label_in_rdoc_s_markup = assert_empty linked("See rdoc-label:install.\n", markup: :rdoc)

  def test_leaves_out_a_link_whose_target_holds_the_image_scheme_after_its_start
    store = RDoc::Store.new(RDoc::Options.new)
    formatter = RDoc::Markup::ToHtmlCrossref.new("doc/guide_md.html", store.add_file("doc/guide.md"))
    formatter.handle_RDOCLINK("rdoc-ref:notes-rdoc-image:chart.png")

    assert_empty store.linked_files
  end

  def test_notes_an_image_from_outside_the_project_for_the_link_check
    _, store = convert("rdoc-image:../../../logo.png:Logo and {a chart}[../../../chart.png]", markup: :rdoc, part: Parts.gem)

    assert_equal %w[../../../logo.png ../../../chart.png].map { RDoculous::OutsideImage.new(page: "doc/guide_md.html", href: it) }, store.page_notes.links
    assert_empty store.linked_files
  end

  def test_leaves_rdoc_s_html_as_it_was = assert_equal(
    %(\n<p><a href="data.csv">the prices</a> <img src="images/chart.png" alt="chart"></p>\n),
    render("[the prices](data.csv) ![chart](images/chart.png)\n").first
  )

  private def linked(text, markup: :markdown, **) = render(text, markup:, **).last.to_a

  private def render(text, **) = convert(text, **).then { |html, store| [html, store.linked_files] }

  private def convert(text, markup: :markdown, page: "doc/guide.md", from: "doc/guide_md.html", part: nil, pages: PAGES.to_h { [it, RDoc::Parser::Simple] })
    store = RDoc::Store.new(RDoc::Options.new)
    store.options.main_page = "README.md"
    store.options.place(part) if part
    pages.each { |path, parser| store.add_file(path, parser:) }
    document = (markup == :markdown) ? RDoc::Markdown.parse(text) : RDoc::Markup.parse(text)
    [RDoc::Markup::ToHtmlCrossref.new(from, store.add_file(page)).convert(document), store]
  end
end
