# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: MIT-0

require_relative "test_helper"
require_relative "support/parts"

class RootLinksTest < Minitest::Test
  def test_leads_a_link_from_the_file_s_folder = assert_includes main_page("{the guide}[guide.md#a]"), 'href="profile/guide_md.html#a"'

  def test_leads_an_image_from_the_file_s_folder = assert_includes main_page("rdoc-image:images/logo.png"), 'src="profile/images/logo.png"'

  def test_keeps_the_alt_text_of_an_image = assert_includes main_page("rdoc-image:images/logo.png:Logo"), 'src="profile/images/logo.png" alt="Logo"'

  def test_leads_a_link_out_of_the_file_s_folder_through_the_folder = assert_includes main_page("{the license}[../LICENSE.txt]"), 'href="profile/../LICENSE.txt"'

  def test_notes_the_file_an_image_shows = assert_equal %w[profile/images/logo.png], noted("index.html", "rdoc-image:images/logo.png")

  def test_sends_a_link_to_the_page_s_file_to_the_index = assert_includes main_page("{top}[README.rdoc#x]", main_page: "profile/README.rdoc"), 'href="index.html#x"'

  def test_leaves_a_link_on_the_page_of_the_file_as_it_leads_from_there = assert_includes render("profile/README_rdoc.html", "rdoc-image:images/logo.png"), 'src="images/logo.png"'

  def test_leads_an_image_from_the_project_s_root_to_the_file = assert_equal %w[doc/chart.png ../doc/chart.png], urls("rdoc-image:/doc/chart.png:Chart")

  def test_leads_a_link_from_the_project_s_root_to_the_file = assert_equal %w[data/a&amp;b.csv?raw=1#top ../data/a&amp;b.csv?raw=1#top], urls("{the data}[/data/a&b.csv?raw=1#top]")

  def test_leads_a_link_from_the_project_s_root_to_a_file_whose_name_is_percent_encoded = assert_equal %w[data/my%20prices.csv ../data/my%20prices.csv], urls("{the data}[/data/my%20prices.csv]")

  def test_sends_a_link_from_the_project_s_root_to_the_file_s_page = assert_equal %w[profile/guide_md.html#a ../profile/guide_md.html#a], urls("{the guide}[/profile/guide.md#a]")

  def test_sends_a_link_from_the_project_s_root_to_the_main_page = assert_equal %w[index.html ../index.html], urls("{the profile}[/profile/README.rdoc]", main_page: "profile/README.rdoc")

  def test_leads_a_link_in_a_markdown_comment_from_the_project_s_root = assert_includes convert("Shop/Cart.html", RDoc::Markdown.parse("![Chart](/doc/chart.png)")).first, 'src="../doc/chart.png" alt="Chart"'

  def test_notes_the_file_a_link_from_the_project_s_root_leads_to = assert_equal %w[doc/chart.png data/a&b.csv], noted("Shop/Cart.html", "rdoc-image:/doc/chart.png {the data}[/data/a&b.csv]")

  def test_leaves_an_address_where_the_project_has_no_file_as_rdoc_writes_it = assert_equal %w[/about.html /docs/guide_md.html#a /doc / /#top //example.com/data/a.csv /../data/a.csv /logo.png] * 2, urls("{a}[/about.html] {b}[/docs/guide.md#a] {c}[/doc] {d}[/] {e}[/#top] {f}[//example.com/data/a.csv] {g}[/../data/a.csv] rdoc-image:/logo.png")

  def test_leads_a_link_in_a_gem_s_folder_from_the_folder = assert_equal %w[../doc/chart.png /gems/cart/doc/chart.png], render("Shop/Cart.html", "rdoc-image:/doc/chart.png rdoc-image:/gems/cart/doc/chart.png", part: Parts.gem(all: FILES)).scan(URL).flatten

  def test_notes_no_file_for_an_address_that_stays_as_rdoc_writes_it = assert_empty noted("index.html", "{About us}[/about.html] rdoc-image:/logo.png")

  FILES = %w[profile/README.rdoc profile/guide.md doc/chart.png data/a&b.csv].to_h { [it, ""] }.merge("data/my prices.csv" => "", "data/a.csv" => "").freeze

  URL = /(?:href|src)="([^"]*)"/

  # Of the main page, and of a page in a folder.
  private def urls(text, **) = %w[index.html Shop/Cart.html].flat_map { |page| render(page, text, **).scan(URL).flatten }

  private def main_page(text, **) = render("index.html", text, **)

  private def render(from_path, text, **) = convert(from_path, RDoc::Markup.parse(text), **).first

  private def noted(from_path, text) = convert(from_path, RDoc::Markup.parse(text)).last.to_a

  private def convert(from_path, document, main_page: nil, part: Parts.docs(all: FILES))
    options = RDoc::Options.new
    options.main_page = main_page
    options.place(part)
    store = RDoc::Store.new(options)
    store.add_file("profile/guide.md", parser: RDoc::Parser::Simple)
    [RDoc::Markup::ToHtmlCrossref.new(from_path, store.add_file("profile/README.rdoc")).convert(document), store.linked_files]
  end
end
