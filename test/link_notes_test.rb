# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: MIT-0

require_relative "test_helper"
require_relative "support/parts"

class LinkNotesTest < Minitest::Test
  def test_notes_the_href_a_link_in_markup_has_on_the_page = assert_equal [["doc/guide_md.html", "tour_md.html#start"]], links("[the tour](tour.md#start)")

  def test_notes_the_href_a_link_to_a_source_file_without_a_listing_has_on_the_page = assert_equal ["../lib/shop/cart.rb"], links("[the cart](../lib/shop/cart.rb)").map(&:last)

  def test_notes_each_link_of_a_page = assert_equal %w[a.html b.html], links("[a](a.html) and [b](b.html)").map(&:last)

  def test_notes_an_image_that_a_page_shows = assert_equal ["doc/guide_md.html shows chart.png, which leads nowhere"], notes_of(RDoc::Markdown.parse("![A chart](chart.png)")).links.map(&:to_s)

  def test_notes_an_image_in_rdoc_s_markup_in_each_form_that_rdoc_writes_it_for = assert_equal %w[a.png b.png c.png].map { "Shop.html shows #{it}, which leads nowhere" }, references("rdoc-image:a.png link:b.png {rdoc-image:c.png}[https://example.com/]").grep(/shows/)

  def test_notes_no_image_for_a_link_to_one_of_which_rdoc_writes_the_text_alone
    store = RDoc::Store.new(RDoc::Options.new)

    assert_equal "\n<p>See a chart.</p>\n", RDoc::Markup::ToHtmlCrossref.new("page.html", store.add_file("doc/guide.rdoc")).convert("See {a chart}[chart.png].")
    assert_empty store.page_notes.links
  end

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

  def test_notes_a_reference_that_rdoc_finds_nothing_for_with_braces_or_without = assert_equal ["Shop.html links to rdoc-ref:Till, which leads nowhere", "Shop.html links to rdoc-ref:Shop#till, which leads nowhere"], references("See {the till}[rdoc-ref:Till], rdoc-ref:Till and rdoc-ref:Shop#till")

  def test_notes_no_such_reference_when_the_options_of_the_run_turn_rdoc_s_warning_off = assert_equal ["Shop.html links to Shop/Cart.html, which leads nowhere"], references("See rdoc-ref:Till and rdoc-ref:Cart", RDoc::Options.new.tap { it.warn_missing_rdoc_ref = false })

  def test_finds_nothing_for_such_a_reference_whatever_the_site_has = refute RDoculous::MissingReference.new(page: "Shop.html", href: "rdoc-ref:Till").leads_within?(nil)

  def test_notes_where_a_reference_without_braces_leads = assert_equal ["Shop.html links to Shop/Cart.html, which leads nowhere", "Shop.html links to Shop.html#module-shop-prices, which leads nowhere"], references("See rdoc-ref:Cart and rdoc-ref:Shop@Prices")

  def test_notes_no_name_of_a_class_without_a_heading_that_rdoc_links_or_doesn_t_find = assert_empty references("See Cart, Shop::Till, and +Cart+.")

  def test_notes_where_a_name_with_a_heading_leads = assert_equal ["Shop.html links to Shop.html#module-shop-big-prices, which leads nowhere"], references("See Shop@Big+prices.")

  def test_notes_nothing_for_an_e_mail_address_or_a_name_that_rdoc_doesn_t_find_or_that_a_backslash_is_before = assert_empty references("Ask support@shop.example to use actions/checkout@v7, \\Shop@Prices, or <tt>\\Shop@Prices</tt>.")

  def test_notes_no_link_for_a_name_with_a_version = assert_empty references("See Shop@v7.")

  def test_notes_no_link_for_a_name_with_a_heading_that_is_code = assert_empty references("See <tt>Shop@Prices</tt> and <code>Shop@Prices</code>.")

  def test_notes_no_link_for_a_name_in_code_that_a_backslash_is_before_in_a_file_s_form = assert_empty references("See <tt>\\Shop@Prices</tt> and <tt>\\Shop#till@v7</tt>.")

  def test_takes_a_name_after_code_for_what_it_reads_as = assert_equal ["Shop.html links to Shop.html#module-shop-big-prices, which leads nowhere"], references("See <tt>Shop@usage</tt> and Shop@Big+prices.")

  def test_takes_a_reference_with_rdoc_ref_before_it_for_a_link_whatever_follows_the_at = assert_equal ["Shop.html links to Shop.html#module-shop-v7, which leads nowhere"], references("See rdoc-ref:Shop@v7.")

  def test_takes_a_name_in_backticks_for_code = assert_empty references(RDoc::Markdown.parse("See `Shop@Prices`."))

  # The image is outside the project's root, so it's noted as a link is.
  FETCH = "= Set up\n\nTakes ENV['rack'].\n\nrdoc-image:../../logo.png {the till}[rdoc-ref:Till]\n"

  # Code is full of brackets, and RDoc reads such a file as text in its markup.
  def test_notes_no_link_in_a_file_that_rdoc_takes_as_plain_text = assert_empty %w[Gemfile LICENSE web/shop.js README.adoc README/Gemfile notes.txt.erb].flat_map { plain(it).links }

  def test_notes_the_links_of_a_file_in_rdoc_s_markup = %w[README doc/README NOTES.TXT notes.txt doc/guide.rdoc].each { assert_equal ["page.html shows ../../logo.png, which is outside the project's root", "page.html links to rdoc-ref:Till, which leads nowhere"], plain(it).links.map(&:to_s), it }

  def test_notes_the_anchors_of_a_file_that_rdoc_takes_as_plain_text = assert_equal Set["set-up", "label-Set+up"], plain("Rakefile").anchors["page.html"]

  # RDoc::Parser::C reads the classes of such a file, and has no page of it.
  def test_notes_the_links_in_the_comment_of_a_class_whatever_its_file = assert_equal(%w[gone.html], RDoc::Store.new(RDoc::Options.new).then do |store|
    shop = store.add_file("ext/shop.c", parser: RDoc::Parser::C).add_class(RDoc::NormalClass, "Shop")
    RDoc::Markup::ToHtmlCrossref.new("Shop.html", shop).convert("See {the till}[gone.html].")
    store.page_notes.links.map(&:href)
  end)

  private def plain(name)
    store = RDoc::Store.new(RDoc::Options.new.tap { it.place(Parts.gem("logo.png")) })
    RDoc::Markup::ToHtmlCrossref.new("page.html", store.add_file(name, parser: RDoc::Parser::Simple), warn_missing_rdoc_ref: false).convert(FETCH)
    store.page_notes
  end

  private def references(text, options = RDoc::Options.new) = notes_of_text(text, options).links.map(&:to_s)

  private def notes_of_text(text, options = RDoc::Options.new)
    store = RDoc::Store.new(options)
    shop = store.add_file("lib/shop.rb").add_module(RDoc::NormalModule, "Shop").tap { it.add_class(RDoc::NormalClass, "Cart") }
    RDoc::Markup::ToHtmlCrossref.new("Shop.html", shop, warn_missing_rdoc_ref: false).convert(text.is_a?(String) ? RDoc::Markup.parse(text) : text)
    store.page_notes
  end

  private def links(text) = notes_of(RDoc::Markdown.parse(text)).links.map { [it.page, it.href] }

  private def notes_of(document)
    store = RDoc::Store.new(RDoc::Options.new)
    shop = store.add_file("lib/shop.rb").add_module(RDoc::NormalModule, "Shop")
    shop.add_class(RDoc::NormalClass, "Cart")
    store.add_file("doc/tour.md", parser: RDoc::Parser::Simple)
    RDoc::Markup::ToHtmlCrossref.new("doc/guide_md.html", store.add_file("doc/guide.md")).convert(document)
    store.page_notes
  end
end
