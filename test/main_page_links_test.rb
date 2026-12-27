# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: MIT-0

require_relative "test_helper"

class MainPageLinksTest < Minitest::Test
  def test_leads_a_link_from_the_file_s_folder = assert_includes main_page("{the guide}[guide.md#a]"), 'href="profile/guide_md.html#a"'

  def test_leads_an_image_from_the_file_s_folder = assert_includes main_page("rdoc-image:images/logo.png"), 'src="profile/images/logo.png"'

  def test_keeps_the_alt_text_of_an_image = assert_includes main_page("rdoc-image:images/logo.png:Logo"), 'src="profile/images/logo.png" alt="Logo"'

  def test_leads_a_link_out_of_the_file_s_folder_through_the_folder = assert_includes main_page("{the license}[../LICENSE.txt]"), 'href="profile/../LICENSE.txt"'

  def test_notes_the_file_an_image_shows = assert_equal %w[profile/images/logo.png], noted("index.html", "rdoc-image:images/logo.png")

  def test_sends_a_link_to_the_page_s_file_to_the_index = assert_includes main_page("{top}[README.rdoc#x]", main_page: "profile/README.rdoc"), 'href="index.html#x"'

  def test_leaves_a_link_on_the_page_of_the_file_as_it_leads_from_there = assert_includes render("profile/README_rdoc.html", "rdoc-image:images/logo.png"), 'src="images/logo.png"'

  def test_leaves_a_link_that_starts_with_a_slash_as_rdoc_writes_it = assert_as_rdoc_writes("{About us}[/about.html] {the guide}[/profile/guide.md#a]", %w[/about.html /profile/guide_md.html#a])

  def test_leaves_an_image_that_starts_with_a_slash_as_rdoc_writes_it = assert_as_rdoc_writes("rdoc-image:/logo.png:Logo {rdoc-image:/a.png}[/b.html]", %w[/logo.png /b.html /a.png])

  def test_leaves_a_link_in_a_markdown_comment_that_starts_with_a_slash_as_rdoc_writes_it = assert_includes convert("Shop.html", RDoc::Markdown.parse("[About us](/about.html) ![Logo](/logo.png)")).first, '<a href="/about.html">About us</a> <img src="/logo.png" alt="Logo">'

  def test_notes_no_file_for_an_address_that_starts_with_a_slash = assert_empty noted("index.html", "{About us}[/about.html] rdoc-image:/logo.png")

  private def assert_as_rdoc_writes(text, urls) = %w[index.html Shop/Cart.html].each { |page| assert_equal urls, render(page, text).scan(/(?:href|src)="([^"]*)"/).flatten }

  private def main_page(text, **) = render("index.html", text, **)

  private def render(from_path, text, **) = convert(from_path, RDoc::Markup.parse(text), **).first

  private def noted(from_path, text) = convert(from_path, RDoc::Markup.parse(text)).last.to_a

  private def convert(from_path, document, main_page: nil)
    options = RDoc::Options.new
    options.main_page = main_page
    store = RDoc::Store.new(options)
    store.add_file("profile/guide.md", parser: RDoc::Parser::Simple)
    [RDoc::Markup::ToHtmlCrossref.new(from_path, store.add_file("profile/README.rdoc")).convert(document), store.linked_files]
  end
end
