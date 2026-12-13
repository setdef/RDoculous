# frozen_string_literal: true

require_relative "test_helper"

class CatchAllSectionTest < Minitest::Test
  ROLES = RDoculous::Page.new(path: "docs/contributors/roles_md.html", title: "Roles", file: "docs/contributors/roles.md")

  LEARN_MORE = RDoculous::CatchAllSection.new(title: "Learn More")

  def test_holds_no_page_by_itself = assert_equal false, LEARN_MORE.holds?(ROLES)

  def test_catches_all = assert LEARN_MORE.catch_all?

  def test_has_its_title_as_its_anchor_text = assert_equal "Learn More", LEARN_MORE.anchor_text

  def test_is_called_pages_without_a_title = assert_equal "Pages", RDoculous::CatchAllSection.new(title: nil).anchor_text

  def test_shows_its_pages_from_the_root_called_by_its_anchor_text = assert_equal [[], "Learn More", [ROLES]], LEARN_MORE.folder([ROLES]).then { [it.path, it.anchor_text, it.pages] }
end
