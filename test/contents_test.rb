# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

require_relative "test_helper"

class ContentsTest < Minitest::Test
  GUIDE = RDoculous::Page.new(path: "doc/guide_md.html", title: "The <code>guide</code>", file: "doc/guide.md")
  START = RDoculous::Page.new(path: "doc/tour/start_md.html", title: "Start here", file: "doc/tour/start.md")
  NOTES = RDoculous::Page.new(path: "README_ja_md.html", title: "Notes", file: "README_ja.md")

  def test_lists_a_page_by_its_title = assert_includes html, %(<a href="./doc/guide_md.html">The <code>guide</code></a>)

  def test_lists_a_page_at_the_root_before_the_folders = assert_match(%r{\A<ul class="nav-list"><li><a href="\./README_ja_md\.html">Notes</a></li><li><details>}, html)

  def test_nests_each_folder_in_its_parent_after_its_pages = assert_equal(
    '<ul class="nav-list"><li><a href="./README_ja_md.html">Notes</a></li>' \
      '<li><details><summary>Doc</summary><ul class="link-list"><li><a href="./doc/guide_md.html">The <code>guide</code></a></li>' \
      '<li><details><summary>Tour</summary><ul class="link-list"><li><a href="./doc/tour/start_md.html">Start here</a></li></ul></details></li>' \
      "</ul></details></li></ul>",
    html
  )

  def test_links_from_a_page_in_a_folder = assert_includes html(prefix: Pathname("../..")), %(href="../../doc/tour/start_md.html")

  def test_opens_and_closes_a_folder_by_its_name_without_a_link = assert_includes html(prefix: Pathname("../..")), "<summary>Tour</summary>"

  def test_humanizes_and_title_cases_a_folder_s_name = assert_includes html([RDoculous::Page.new(path: "docs/for_contributors/x_md.html", title: "X", file: "docs/for_contributors/x.md")]), ">For Contributors</summary>"

  def test_splits_a_folder_s_name_into_words_at_each_hyphen = assert_includes html([RDoculous::Page.new(path: "how-to/x_md.html", title: "X", file: "how-to/x.md")]), ">How To</summary>"

  def test_marks_the_page_being_read = assert_includes html(current: "doc/tour/start_md.html"), %(<a href="./doc/tour/start_md.html" aria-current="page">Start here</a>)

  def test_marks_only_the_page_being_read = assert_equal 1, html(current: "doc/tour/start_md.html").scan("aria-current").size

  def test_opens_each_folder_that_holds_the_page_being_read = assert_equal 2, html(current: "doc/tour/start_md.html").scan("<details open>").size

  def test_opens_only_the_folders_that_hold_the_page_being_read = assert_equal 1, html(current: "doc/guide_md.html").scan("<details open>").size

  def test_opens_no_folder_for_a_page_it_doesn_t_list = refute_includes html(current: "Shop.html"), "open"

  def test_escapes_a_folder_s_name = assert_includes html([RDoculous::Page.new(path: "a_b/x_md.html", title: "X", file: "a&b/x.md")]), "<summary>A&amp;b</summary>"

  def test_leads_to_a_page_whatever_its_file_is_called = assert_includes html([RDoculous::Page.new(path: "why? #1/a&b 100%_md.html", title: "X", file: "why? #1/a&b 100%.md")], prefix: Pathname("../..")), %(href="../../why%3F%20%231/a%26b%20100%25_md.html")

  def test_has_the_root_of_each_section = assert_equal [%w[doc], []], RDoculous::Contents.new(roots: [RDoculous::Folder.new(path: %w[doc], pages: [GUIDE]), RDoculous::Folder.root([NOTES])], prefix: Pathname("."), current: nil).roots.map(&:path)

  def test_lists_each_group_before_the_folder_s_pages_titled_without_a_link = assert_equal(
    '<ul class="nav-list"><li><details><summary>Walkthrough</summary><ul class="link-list"><li><a href="./doc/tour/start_md.html">Start here</a></li></ul></details></li>' \
      '<li><a href="./README_ja_md.html">Notes</a></li></ul>',
    grouped
  )

  def test_opens_a_group_that_holds_the_page_being_read = assert_includes grouped(current: "doc/tour/start_md.html"), "<li><details open><summary>Walkthrough</summary>"

  def test_opens_a_folder_whose_group_holds_the_page_being_read = assert sections(current: "doc/guide_md.html").open?(sections.roots.first)

  def test_opens_every_section_on_a_page_outside_files_mode = assert(%w[doc/guide_md.html README_ja_md.html].all? { |current| sections(current:).then { |contents| contents.roots.all? { contents.open_section?(it) } } })

  def test_opens_every_section_on_a_page_no_section_lists = sections(current: "Shop.html").then { |contents| assert(contents.roots.all? { contents.open_section?(it) }) }

  def test_opens_only_the_section_that_holds_a_page_in_files_mode = sections(naming: FILES, current: "doc/guide_md.html").then { |contents| assert_equal [true, false], contents.roots.map { contents.open_section?(it) } }

  def test_closes_the_other_sections_on_a_page_in_files_mode = assert sections(naming: FILES, current: "doc/guide_md.html").closes_other_sections?

  def test_leaves_the_other_sections_open_on_a_page_in_pages_mode = refute sections(current: "doc/guide_md.html").closes_other_sections?

  def test_leaves_the_other_sections_open_on_a_page_outside_the_files_mode_section = refute sections(naming: FILES, current: "README_ja_md.html").closes_other_sections?

  def test_escapes_a_group_s_anchor_text = assert_includes grouped(called: "Tour & more"), "<summary>Tour &amp; more</summary>"

  FILES = RDoculous::Naming::Files.new(calls: RDoculous::Calls::NONE)

  private def sections(naming: RDoculous::Naming::PAGES, current: nil) = RDoculous::Contents.new(roots: [RDoculous::Folder.new(path: %w[doc], pages: [START], naming:, groups: [RDoculous::Folder.new(path: %w[doc], pages: [GUIDE], naming:)]), RDoculous::Folder.root([NOTES])], prefix: Pathname("."), current:)

  private def grouped(current: nil, called: "Walkthrough") = RDoculous::Folder.new(path: [], pages: [NOTES], groups: [RDoculous::Folder.new(path: %w[doc tour], pages: [START], called:)]).then { RDoculous::Contents.new(roots: [it], prefix: Pathname("."), current:).list(it, "nav-list") }.delete("\n")

  private def html(pages = [GUIDE, START, NOTES], prefix: Pathname("."), current: nil) = RDoculous::Folder.root(pages).then { RDoculous::Contents.new(roots: [it], prefix:, current:).list(it, "nav-list") }.delete("\n")
end
