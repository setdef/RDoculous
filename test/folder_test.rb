# frozen_string_literal: true

require_relative "test_helper"

class FolderTest < Minitest::Test
  GUIDE = RDoculous::Page.new(path: "doc/guide_md.html", title: "Guide", folders: %w[doc])
  START = RDoculous::Page.new(path: "doc/tour/start_md.html", title: "Start here", folders: %w[doc tour])
  STOP = RDoculous::Page.new(path: "doc/tour/stop_md.html", title: "Stop", folders: %w[doc tour])
  FAQ = RDoculous::Page.new(path: "docs/faq_md.html", title: "FAQ", folders: %w[docs])
  NOTES = RDoculous::Page.new(path: "README_ja_md.html", title: "Notes", folders: [])

  ROOT = RDoculous::Folder.root([GUIDE, START, NOTES, FAQ, STOP])

  def test_holds_every_page_at_its_root = assert_equal [GUIDE, START, NOTES, FAQ, STOP], ROOT.pages

  def test_has_the_pages_of_its_own_at_the_root = assert_equal [NOTES], ROOT.own_pages

  def test_has_its_folders_in_the_order_their_first_pages_come = assert_equal [%w[doc], %w[docs]], ROOT.folders.map(&:path)

  def test_has_the_pages_in_a_folder_and_below_it = assert_equal [GUIDE, START, STOP], ROOT.folders.first.pages

  def test_has_the_pages_of_a_folder_s_own = assert_equal [GUIDE], ROOT.folders.first.own_pages

  def test_has_a_folder_in_a_folder = assert_equal [%w[doc tour]], ROOT.folders.first.folders.map(&:path)

  def test_is_named_for_its_last_folder = assert_equal "tour", ROOT.folders.first.folders.first.name

  def test_finds_a_folder_right_in_it_by_name = assert_equal [[%w[doc tour]], []], [ROOT.folders.first.named("tour").map(&:path), ROOT.named("tour").map(&:path)]

  def test_comes_before_every_folder_below_it_outermost_first = assert_equal [%w[doc], %w[doc tour]], ROOT.folders.first.with_folders_below.map(&:path)

  def test_holds_no_page_of_another_folder = assert_equal [FAQ], ROOT.folders.last.pages
end
