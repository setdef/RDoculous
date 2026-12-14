# frozen_string_literal: true

require_relative "test_helper"

class FolderTest < Minitest::Test
  GUIDE = RDoculous::Page.new(path: "doc/guide_md.html", title: "Guide", file: "doc/guide.md")
  START = RDoculous::Page.new(path: "doc/tour/start_md.html", title: "Start here", file: "doc/tour/start.md")
  STOP = RDoculous::Page.new(path: "doc/tour/stop_md.html", title: "Stop", file: "doc/tour/stop.md")
  FAQ = RDoculous::Page.new(path: "docs/faq_md.html", title: "FAQ", file: "docs/faq.md")
  NOTES = RDoculous::Page.new(path: "README_ja_md.html", title: "Notes", file: "README_ja.md")

  ROOT = RDoculous::Folder.root([GUIDE, START, NOTES, FAQ, STOP])

  GROUPED = RDoculous::Folder.new(path: [], pages: [NOTES], groups: [RDoculous::Folder.new(path: %w[doc tour], pages: [START])])

  # A naming that names each folder and page by its path, so a test can tell
  # which naming named it.
  module ByPath
    def self.folder(path) = path.join("/")

    def self.page(page) = page.file
  end

  def test_holds_every_page_at_its_root = assert_equal [GUIDE, START, NOTES, FAQ, STOP], ROOT.pages

  def test_has_the_pages_of_its_own_at_the_root = assert_equal [NOTES], ROOT.own_pages

  def test_has_its_folders_in_the_order_their_first_pages_come = assert_equal [%w[doc], %w[docs]], ROOT.folders.map(&:path)

  def test_has_the_pages_in_a_folder_and_below_it = assert_equal [GUIDE, START, STOP], ROOT.folders.first.pages

  def test_has_the_pages_of_a_folder_s_own = assert_equal [GUIDE], ROOT.folders.first.own_pages

  def test_has_a_folder_in_a_folder = assert_equal [%w[doc tour]], ROOT.folders.first.folders.map(&:path)

  def test_has_the_anchor_text_it_is_called = assert_equal "Learn More", RDoculous::Folder.new(path: %w[doc], pages: [GUIDE], called: "Learn More").anchor_text

  def test_is_named_for_its_last_folder = assert_equal "tour", ROOT.folders.first.folders.first.name

  def test_comes_before_every_folder_below_it_outermost_first = assert_equal [%w[doc], %w[doc tour]], ROOT.folders.first.with_folders_below.map(&:path)

  def test_names_a_folder_in_it_by_its_naming = assert_equal "doc/tour", ROOT.with(naming: ByPath).folders.first.folders.first.anchor_text

  def test_names_its_pages_by_its_naming = assert_equal "doc/guide.md", RDoculous::Folder.new(path: %w[doc], pages: [GUIDE], naming: ByPath).then { it.anchor_text_of(it.own_pages.first) }

  def test_lists_its_pages_then_its_groups_pages = assert_equal [NOTES, START], GROUPED.listed_pages

  def test_holds_no_page_of_another_folder = assert_equal [FAQ], ROOT.folders.last.pages
end
