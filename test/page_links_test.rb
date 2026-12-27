# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: MIT-0

require_relative "test_helper"
require_relative "support/parts"

class PageLinksTest < Minitest::Test
  PAGES = { "demos/app.js" => RDoculous::Listing, %(doc/other".md) => RDoc::Parser::Simple }.freeze

  def test_leads_a_link_to_a_ruby_file_in_lib_without_a_listing_to_the_file = assert_includes link("../lib/shop/cart.rb#L3-L5"), 'href="../lib/shop/cart.rb#L3-L5"'

  def test_leads_a_link_to_a_signature_in_sig_to_the_file = assert_includes link("../sig/shop/cart.rbs"), 'href="../sig/shop/cart.rbs"'

  def test_leads_a_link_to_a_ruby_file_without_a_listing_to_the_file = assert_includes link("../examples/cart.rb"), 'href="../examples/cart.rb"'

  def test_leads_a_link_to_a_ruby_file_without_a_listing_from_a_page_in_another_folder = assert_includes link("../../test/cli/new_test.rb", from: "doc/guides/start_md.html"), 'href="../../test/cli/new_test.rb"'

  def test_leads_a_link_out_of_the_project_to_the_host_with_its_label = assert_includes link(%(../../../a&b".md#top), part: Parts.gem(%(/a&b".md))), %(<a href="https://example.com/a&amp;b&quot;.md#top">the cart</a>)

  def test_escapes_the_url_of_a_file_for_html = assert_includes link(%(cart"s.rb)), 'href="cart&quot;s.rb"'

  def test_keeps_the_query_of_a_link_to_a_file = assert_includes link("../lib/shop/cart.rb?plain=1#L3"), 'href="../lib/shop/cart.rb?plain=1#L3"'

  def test_keeps_the_label_of_a_link_to_a_file = assert_includes link("../lib/shop/cart.rb"), ">the cart</a>"

  def test_notes_a_ruby_file_without_a_listing_to_copy = assert_equal [%w[lib/shop/cart.rb], %w[sig/shop/cart.rbs], %w[examples/cart.rb]], %w[../lib/shop/cart.rb ../sig/shop/cart.rbs ../examples/cart.rb].map { linked_files(it) }

  def test_sends_a_link_to_a_file_with_a_listing_to_its_page_with_its_fragment = assert_includes link("../demos/app.js#top", part: Parts.scripts), 'href="../demos/app_js.html#top"'

  def test_escapes_the_page_s_url_for_html = assert_includes link(%(other%22.md#a"b)), 'href="other&quot;_md.html#a&quot;b"'

  def test_leaves_a_link_to_a_file_of_a_type_no_section_lists_as_it_is = assert_includes link("../demos/app.css", part: Parts.scripts), 'href="../demos/app.css"'

  def test_sends_a_link_to_the_main_page_to_the_index = assert_includes main_page_link("doc/guide_md.html", "../README.md"), 'href="../index.html"'

  def test_keeps_the_fragment_of_a_link_to_the_main_page = assert_includes main_page_link("doc/guides/start_md.html", "../../README.md#install"), 'href="../../index.html#install"'

  def test_sends_a_link_from_the_main_page_to_itself_to_the_index = assert_includes main_page_link("index.html", "README.md#usage", file: "README.md"), 'href="index.html#usage"'

  def test_sends_a_link_to_another_markdown_file_to_its_page = assert_includes main_page_link("doc/guide_md.html", "other.md"), 'href="other_md.html"'

  def test_sends_a_link_to_a_file_of_the_main_page_s_name_in_another_folder_to_its_page = assert_includes main_page_link("doc/guide_md.html", "README.md"), 'href="README_md.html"'

  def test_sends_a_link_to_the_main_page_s_file_to_its_page_when_there_is_no_main_page = assert_includes main_page_link("doc/guide_md.html", "../README.md", main_page: nil), 'href="../README_md.html"'

  def test_keeps_the_label_of_a_link_to_the_main_page = assert_includes main_page_link("doc/guide_md.html", "../README.md"), ">the README</a>"

  private def link(url, from: "doc/guide_md.html", part: nil) = render(url, from, part).first

  private def linked_files(url) = render(url, "doc/guide_md.html", nil).last.to_a

  private def render(url, from, part)
    store = shop
    store.options.place(part) if part
    PAGES.each { |path, parser| store.add_file(path, parser:) }
    page = store.add_file("doc/guide.md")
    [RDoc::Markup::ToHtmlCrossref.new(from, page).convert(RDoc::Markdown.parse("[the cart](#{url})")), store.linked_files]
  end

  private def main_page_link(from_path, url, main_page: "README.md", file: "doc/guide.md")
    options = RDoc::Options.new
    options.main_page = main_page
    store = RDoc::Store.new(options)
    %w[README.md doc/README.md doc/other.md].each { store.add_file(it, parser: RDoc::Parser::Simple) }
    page = store.add_file(file)
    RDoc::Markup::ToHtmlCrossref.new(from_path, page).convert(RDoc::Markdown.parse("[the README](#{url})"))
  end

  # Has Shop::Cart, whose page a link to lib/shop/cart.rb must not lead to.
  private def shop
    store = RDoc::Store.new(RDoc::Options.new)
    store.add_file("lib/shop.rb").add_module(RDoc::NormalModule, "Shop").add_class(RDoc::NormalClass, "Cart")
    store
  end
end
