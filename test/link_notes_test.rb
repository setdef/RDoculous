# frozen_string_literal: true

require_relative "test_helper"
require_relative "support/parts"

class LinkNotesTest < Minitest::Test
  def test_notes_the_href_a_link_in_markup_has_on_the_page = assert_equal [["doc/guide_md.html", "tour_md.html#start"]], links("[the tour](tour.md#start)")

  def test_notes_the_href_a_link_has_once_rdoc_has_sent_it_to_a_class_page = assert_equal ["../Shop/Cart.html"], links("[the cart](../lib/shop/cart.rb)").map(&:last)

  def test_notes_each_link_of_a_page = assert_equal %w[a.html b.html], links("[a](a.html) and [b](b.html)").map(&:last)

  def test_notes_no_link_for_an_image = assert_empty links("![A chart](chart.png)")

  def test_notes_the_page_in_the_version_of_a_run_in_a_folder_of_it = assert_equal [["examples/cart/app_rb.html", "../b.html"]], links("[b](../b.html)", from: "cart/app_rb.html", part: Parts.placed)

  def test_notes_the_links_and_anchors_of_raw_html
    notes = notes_of(RDoc::Markup::Document.new(RDoc::Markup::Raw.new(%(<a href="a.html" id="start">A</a>), %(<a name="old"></a>))))

    assert_equal [["doc/guide_md.html", "a.html"]], notes.links.map { [it.page, it.href] }
    assert_equal Set["start", "old"], notes.anchors["doc/guide_md.html"]
  end

  def test_notes_a_tag_of_raw_html_that_spans_lines
    notes = notes_of(RDoc::Markup::Document.new(RDoc::Markup::Raw.new("<a", %(href="a.html">A</a>))))

    assert_equal %w[a.html], notes.links.map(&:href)
  end

  def test_notes_the_links_and_anchors_of_html_it_is_given_and_returns_it
    store = RDoc::Store.new(RDoc::Options.new)
    formatter = RDoc::Markup::ToHtmlCrossref.new("doc/guide_md.html", store.add_file("doc/guide.md"))

    assert_equal %(<a href="a.html" id="x">A</a>), formatter.note_page(%(<a href="a.html" id="x">A</a>))
    assert_equal [["doc/guide_md.html", "a.html"]], store.page_notes.links.map { [it.page, it.href] }
    assert_equal Set["x"], store.page_notes.anchors["doc/guide_md.html"]
  end

  def test_notes_the_id_of_each_heading_with_the_ids_rdoc_gives_a_repeated_one = assert_equal Set["intro", "label-Intro", "intro-1", "label-Intro-1", "usage", "label-Usage"], notes_of(RDoc::Markup.parse("= Intro\n\n= Intro\n\n== Usage\n")).anchors["doc/guide_md.html"]

  def test_notes_the_ids_of_a_heading_on_the_page_in_the_version = assert_equal ["examples/cart/app_rb.html"], notes_of(RDoc::Markup.parse("= Intro\n"), from: "cart/app_rb.html", part: Parts.placed).anchors.keys

  private def links(text, from: "doc/guide_md.html", part: nil) = notes_of(RDoc::Markdown.parse(text), from:, part:).links.map { [it.page, it.href] }

  private def notes_of(document, from: "doc/guide_md.html", part: nil)
    store = RDoc::Store.new(RDoc::Options.new)
    store.options.place(part) if part
    shop = store.add_file("lib/shop.rb").add_module(RDoc::NormalModule, "Shop")
    shop.add_class(RDoc::NormalClass, "Cart")
    RDoc::Markup::ToHtmlCrossref.new(from, store.add_file("doc/guide.md")).convert(document)
    store.page_notes
  end
end
