# frozen_string_literal: true

require_relative "test_helper"

class FolderIndexTest < Minitest::Test
  APP = RDoculous::Page.new(path: "examples/v1_0/app_rb.html", title: "<code>app.rb</code>", folders: %w[examples v1.0])
  README = RDoculous::Page.new(path: "examples/v1_0/README_md.html", title: "Version &amp; 1.0", folders: %w[examples v1.0])
  LOGO = RDoculous::Page.new(path: "examples/v1_0/logo/draw_rb.html", title: "Draw", folders: %w[examples v1.0 logo])
  GUIDE = RDoculous::Page.new(path: "doc/guide_md.html", title: "Guide", folders: %w[doc])

  ROOT = RDoculous::Folder.root([GUIDE, APP, README, LOGO])

  def test_indexes_the_examples_and_each_folder_below_them = assert_equal [%w[examples], %w[examples v1.0], %w[examples v1.0 logo]], RDoculous::FolderIndex.of(ROOT).map { it.folder.path }

  def test_indexes_nothing_without_examples = assert_empty RDoculous::FolderIndex.of(RDoculous::Folder.root([GUIDE]))

  def test_lies_in_the_folder_where_rdoc_writes_the_folder_s_pages = assert_equal "examples/v1_0/index.html", index.path

  def test_is_named_for_the_folder_s_path = assert_equal %w[examples/v1.0 examples/v1.0], [index.full_name, index.page_name]

  def test_says_what_the_folder_holds_for_the_page_s_description = assert_equal "An index of the examples in this folder.", index.comment

  def test_lists_the_folder_s_pages_by_title_then_its_folders = assert_equal(
    [["app_rb.html", "<code>app.rb</code>"], ["README_md.html", "Version &amp; 1.0"], ["logo/index.html", "logo/"]],
    index.description.scan(%r{<li><a href="([^"]+)">(.*?)</a></li>})
  )

  def test_heads_the_list_with_the_folder_s_path = assert_match %r{\A<h1>examples/v1\.0</h1>\n<ul>}, index.description

  private def index = RDoculous::FolderIndex.of(ROOT)[1]
end
