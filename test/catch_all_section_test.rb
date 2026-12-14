# frozen_string_literal: true

require_relative "test_helper"

class CatchAllSectionTest < Minitest::Test
  ROLES = RDoculous::Page.new(path: "docs/contributors/roles_md.html", title: "Roles", file: "docs/contributors/roles.md")

  LEARN_MORE = RDoculous::CatchAllSection.new(title: "Learn More")

  def test_covers_no_file_by_itself = assert_equal false, LEARN_MORE.covers?("docs/contributors/roles.rb")

  def test_selects_only_the_files_of_its_types_that_it_holds_never_a_markdown_or_rdoc_file = assert_equal [false, false, true, false], %w[test/README.md test/notes.rdoc test/cart_test.rb test/cart.js].map { RDoculous::CatchAllSection.new(title: nil, file_types: RDoculous::FileTypes.new(extensions: %w[.md .rb])).selects?(it) }

  def test_has_no_file_types_by_default = assert_equal RDoculous::FileTypes::NONE, LEARN_MORE.file_types

  def test_catches_all = assert LEARN_MORE.catch_all?

  def test_has_its_title_as_its_anchor_text = assert_equal "Learn More", LEARN_MORE.anchor_text

  def test_is_called_pages_without_a_title = assert_equal "Pages", RDoculous::CatchAllSection.new(title: nil).anchor_text

  def test_gathers_the_pages_its_groups_list_into_them = assert_equal [["Roles", [ROLES]], []], RDoculous::CatchAllSection.new(title: nil, groups: RDoculous::Holders.new(all: [RDoculous::Section.new(title: "Roles", pattern: RDoculous::PathPattern.new(text: "docs/contributors/**"))])).folder([ROLES]).then { |folder| [folder.groups.map { [it.anchor_text, it.pages] }.fetch(0), folder.pages] }

  def test_names_its_folders_by_its_naming = assert_equal ["docs"], RDoculous::CatchAllSection.new(title: nil, naming: FolderTest::ByPath).folder([ROLES]).folders.map(&:anchor_text)

  def test_shows_its_pages_from_the_root_called_by_its_anchor_text = assert_equal [[], "Learn More", [ROLES]], LEARN_MORE.folder([ROLES]).then { [it.path, it.anchor_text, it.pages] }
end
