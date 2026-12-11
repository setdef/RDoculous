# frozen_string_literal: true

require_relative "test_helper"

class ContentsTest < Minitest::Test
  GUIDE = RDoculous::Page.new(path: "doc/guide_md.html", title: "The <code>guide</code>", folders: %w[doc])
  START = RDoculous::Page.new(path: "doc/tour/start_md.html", title: "Start here", folders: %w[doc tour])
  NOTES = RDoculous::Page.new(path: "README_ja_md.html", title: "Notes", folders: [])

  def test_lists_a_page_by_its_title = assert_includes html, %(<a href="./doc/guide_md.html">The <code>guide</code></a>)

  def test_lists_a_page_at_the_root_before_the_folders = assert_match(%r{\A<ul class="nav-list"><li><a href="\./README_ja_md\.html">Notes</a></li><li><details>}, html)

  def test_nests_each_folder_in_its_parent_after_its_pages = assert_equal(
    '<ul class="nav-list"><li><a href="./README_ja_md.html">Notes</a></li>' \
      '<li><details><summary>doc</summary><ul class="link-list"><li><a href="./doc/guide_md.html">The <code>guide</code></a></li>' \
      '<li><details><summary>tour</summary><ul class="link-list"><li><a href="./doc/tour/start_md.html">Start here</a></li></ul></details></li>' \
      "</ul></details></li></ul>",
    html
  )

  def test_links_from_a_page_in_a_folder = assert_includes html(prefix: Pathname("../..")), %(href="../../doc/tour/start_md.html")

  def test_marks_the_page_being_read = assert_includes html(current: "doc/tour/start_md.html"), %(<a href="./doc/tour/start_md.html" aria-current="page">Start here</a>)

  def test_marks_only_the_page_being_read = assert_equal 1, html(current: "doc/tour/start_md.html").scan("aria-current").size

  def test_opens_each_folder_that_holds_the_page_being_read = assert_equal 2, html(current: "doc/tour/start_md.html").scan("<details open>").size

  def test_opens_only_the_folders_that_hold_the_page_being_read = assert_equal 1, html(current: "doc/guide_md.html").scan("<details open>").size

  def test_opens_no_folder_for_a_page_it_doesn_t_list = refute_includes html(current: "Shop.html"), "open"

  def test_escapes_a_folder_s_name = assert_includes html([RDoculous::Page.new(path: "a_b/x_md.html", title: "X", folders: ["a&b"])]), "<summary>a&amp;b</summary>"

  def test_escapes_a_page_s_path = assert_includes html([RDoculous::Page.new(path: "a&b_md.html", title: "X", folders: [])]), %(href="./a&amp;b_md.html")

  def test_is_empty_without_pages = assert_empty contents([])

  def test_is_not_empty_with_a_page = refute_empty contents

  private def html(...) = contents(...).to_s.delete("\n")

  private def contents(pages = [GUIDE, START, NOTES], prefix: Pathname("."), current: nil) = RDoculous::Contents.new(RDoculous::Folder.root(pages), prefix:, current:)
end
