# frozen_string_literal: true

require_relative "test_helper"
require_relative "support/parts"

class PageLinksTest < Minitest::Test
  def test_sends_a_link_to_a_ruby_file_in_lib_to_the_page_of_the_class_its_path_names = assert_includes link("../lib/shop/cart.rb"), 'href="../Shop/Cart.html"'

  def test_sends_a_link_to_a_signature_in_sig_to_the_page_of_the_class_its_path_names = assert_includes link("../sig/shop/cart.rbs"), 'href="../Shop/Cart.html"'

  def test_sends_a_link_to_a_file_whose_path_names_no_class_to_the_module_of_its_folder = assert_includes link("../lib/shop/version.rb"), 'href="../Shop.html"'

  def test_finds_a_class_whose_name_has_an_acronym = assert_includes link("../lib/shop/html_receipt.rb"), 'href="../Shop/HTMLReceipt.html"'

  def test_passes_over_a_class_with_no_page = assert_includes link("../lib/shop/hidden.rb"), 'href="../Shop.html"'

  def test_leaves_out_the_fragment_which_names_lines_of_the_file = assert_includes link("../lib/shop/cart.rb#L3-L5"), 'href="../Shop/Cart.html"'

  def test_keeps_the_label = assert_includes link("../lib/shop/cart.rb"), ">the cart</a>"

  def test_leads_to_the_page_from_a_page_in_another_folder = assert_includes link("../../lib/shop/cart.rb", from: "doc/guides/start_md.html"), 'href="../../Shop/Cart.html"'

  def test_sends_a_link_to_a_ruby_file_whose_folders_name_no_class_to_its_page = assert_includes link("../lib/tasks/release.rb"), 'href="../lib/tasks/release_rb.html"'

  def test_sends_a_link_to_a_ruby_file_outside_lib_to_its_page = assert_includes link("../examples/cart.rb"), 'href="../examples/cart_rb.html"'

  def test_sends_a_link_to_a_file_with_a_listing_to_its_page_with_its_fragment = assert_includes link("../demos/app.js#top", part: Parts.scripts), 'href="../demos/app_js.html#top"'

  def test_escapes_the_page_s_url_for_html = assert_includes link(%(other%22.md#a"b)), 'href="other&quot;_md.html#a&quot;b"'

  def test_leaves_a_link_to_a_file_of_a_type_no_section_lists_as_it_is = assert_includes link("../demos/app.css", part: Parts.scripts), 'href="../demos/app.css"'

  def test_notes_no_file_to_copy_for_a_link_to_a_signature = assert_empty linked_files("../sig/shop/cart.rbs")

  def test_sends_a_link_to_the_class_page_of_another_run_that_the_placement_gives
    store = RDoc::Store.new(RDoc::Options.new)
    store.options.place(Parts.placed(class_pages: RDoculous::ClassPages.new(shop)))
    page = store.add_file("examples/cart/README.md")
    html = RDoc::Markup::ToHtmlCrossref.new("examples/cart/README_md.html", page).convert(RDoc::Markdown.parse("[the cart](../../lib/shop/cart.rb)"))

    assert_includes html, 'href="../../Shop/Cart.html"'
  end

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
    page = store.add_file("doc/guide.md")
    [RDoc::Markup::ToHtmlCrossref.new(from, page).convert(RDoc::Markdown.parse("[the cart](#{url})")), store.linked_files]
  end

  private def main_page_link(from_path, url, main_page: "README.md", file: "doc/guide.md")
    options = RDoc::Options.new
    options.main_page = main_page
    page = RDoc::Store.new(options).add_file(file)
    RDoc::Markup::ToHtmlCrossref.new(from_path, page).convert(RDoc::Markdown.parse("[the README](#{url})"))
  end

  private def shop
    store = RDoc::Store.new(RDoc::Options.new)
    shop = store.add_file("lib/shop.rb").add_module(RDoc::NormalModule, "Shop")
    %w[Cart HTMLReceipt].each { shop.add_class(RDoc::NormalClass, it) }
    shop.add_class(RDoc::NormalClass, "Hidden").document_self = false
    store
  end
end
