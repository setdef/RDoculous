# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

require_relative "test_helper"

class FolderIndexTest < Minitest::Test
  APP = RDoculous::Page.new(path: "examples/v1_0/app_rb.html", title: "<code>app.rb</code>", file: "examples/v1.0/app.rb")
  README = RDoculous::Page.new(path: "examples/v1_0/README_md.html", title: "Version &amp; 1.0", file: "examples/v1.0/README.md")
  LOGO = RDoculous::Page.new(path: "examples/v1_0/logo/draw_rb.html", title: "Draw", file: "examples/v1.0/logo/draw.rb")
  GUIDE = RDoculous::Page.new(path: "doc/guide_md.html", title: "Guide", file: "doc/guide.md")

  README_AT_ROOT = RDoculous::Page.new(path: "CHANGELOG_md.html", title: "Changelog", file: "CHANGELOG.md")

  ROOT = RDoculous::Folder.root([GUIDE, APP, README, LOGO])

  PATHS = RDoculous::IndexPaths.new(Set[])

  def test_indexes_each_folder_and_each_folder_below_it = assert_equal [%w[doc], %w[examples], %w[examples v1.0], %w[examples v1.0 logo]], RDoculous::FolderIndex.of(ROOT, PATHS).map { it.folder.path }

  def test_indexes_nothing_without_a_folder = assert_empty RDoculous::FolderIndex.of(RDoculous::Folder.root([README_AT_ROOT]), PATHS)

  def test_lies_in_the_folder_where_rdoc_writes_the_folder_s_pages = assert_equal "examples/v1_0/index.html", index.path

  def test_is_named_for_the_folder_s_path = assert_equal %w[examples/v1.0 examples/v1.0], [index.full_name, index.page_name]

  def test_lies_in_a_folder_of_guides_too = assert_equal "doc/index.html", RDoculous::FolderIndex.of(ROOT, PATHS).first.path

  def test_says_what_the_folder_holds_for_the_page_s_description = assert_equal "An index of the pages in this folder.", index.comment

  def test_lists_the_folder_s_pages_by_title_then_its_folders = assert_equal(
    [["app_rb.html", "<code>app.rb</code>"], ["README_md.html", "Version &amp; 1.0"], ["logo/index.html", "logo/"]],
    index.description.scan(%r{<li><a href="([^"]+)">(.*?)</a></li>})
  )

  def test_heads_the_list_with_the_folder_s_path = assert_match %r{\A<h1>examples/v1\.0</h1>\n<ul>}, index.description

  def test_puts_html_between_the_title_and_the_list = assert_match %r{\A<h1>examples/v1\.0</h1>\n<hr>\n<ul>}, index.with_under_title("<hr>\n").description

  def test_leads_to_each_page_and_folder_whatever_they_are_called
    pages = ["why? #1/100%", "why? #1/a&b/c"].map { RDoculous::Page.new(path: "#{it}_md.html", title: "X", file: "#{it}.md") }

    assert_equal %w[100%25_md.html a%26b/index.html], RDoculous::FolderIndex.of(RDoculous::Folder.root(pages), PATHS).first.description.scan(/<a href="([^"]*)">/).flatten
  end

  private def index = RDoculous::FolderIndex.of(ROOT, PATHS)[2]
end
