# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

require_relative "test_helper"
require_relative "support/by_path"

class CatchAllSectionTest < Minitest::Test
  ROLES = RDoculous::Page.new(path: "docs/contributors/roles_md.html", title: "Roles", file: "docs/contributors/roles.md")

  LEARN_MORE = RDoculous::CatchAllSection.new(title: "Learn More")

  def test_covers_no_file_by_itself = assert_equal false, LEARN_MORE.covers?("docs/contributors/roles.rb")

  def test_selects_the_files_of_its_types_that_it_holds_but_no_markdown_or_rdoc_file_outside_its_groups = assert_equal [false, false, true, false], %w[test/README.md test/notes.rdoc test/cart_test.rb test/cart.js].map { RDoculous::CatchAllSection.new(title: nil, file_rules: RDoculous::FileRules.new(listed: RDoculous::FileTypes.new(extensions: %w[.md .rb]))).selects?(it) }

  def test_selects_a_markdown_or_rdoc_file_that_one_of_its_groups_covers = assert_equal [true, true, false, false], %w[proofs/README.md proofs/induction/lemma.rdoc proofs/notes.txt docs/README.md].map { RDoculous::CatchAllSection.new(title: "Learn More", groups: RDoculous::Holders.new(all: [RDoculous::Section.new(title: "Proofs", pattern: RDoculous::PathPattern.new(text: "proofs/**"))])).selects?(it) }

  def test_has_the_patterns_of_its_groups_alone = assert_equal [[], %w[.github/**]], [LEARN_MORE, LEARN_MORE.with(groups: RDoculous::Holders.new(all: [RDoculous::Section.new(title: "Roles", pattern: RDoculous::PathPattern.new(text: ".github/**"))]))].map { it.patterns.map(&:text) }

  def test_lists_no_file_by_default = assert_equal RDoculous::FileTypes::NONE, LEARN_MORE.file_rules.listed

  def test_catches_all = assert LEARN_MORE.catch_all?

  def test_has_its_title_as_its_anchor_text = assert_equal "Learn More", LEARN_MORE.anchor_text

  def test_is_called_pages_without_a_title = assert_equal "Pages", RDoculous::CatchAllSection.new(title: nil).anchor_text

  def test_gathers_the_pages_its_groups_list_into_them = assert_equal [["Roles", [ROLES]], []], RDoculous::CatchAllSection.new(title: nil, groups: RDoculous::Holders.new(all: [RDoculous::Section.new(title: "Roles", pattern: RDoculous::PathPattern.new(text: "docs/contributors/**"))])).folder([ROLES]).then { |folder| [folder.groups.map { [it.anchor_text, it.pages] }.fetch(0), folder.pages] }

  def test_names_its_folders_by_its_naming = assert_equal ["docs"], RDoculous::CatchAllSection.new(title: nil, naming: ByPath).folder([ROLES]).folders.map(&:anchor_text)

  def test_has_a_folder_that_catches_all_unlike_those_of_its_groups = assert_equal [true, false], LEARN_MORE.with(groups: RDoculous::Holders.new(all: [RDoculous::Section.new(title: "Roles", pattern: RDoculous::PathPattern.new(text: "docs/contributors/**"))])).folder([ROLES]).then { |folder| [folder, *folder.groups].map(&:catch_all?) }

  def test_shows_its_pages_from_the_root_called_by_its_anchor_text = assert_equal [[], "Learn More", [ROLES]], LEARN_MORE.folder([ROLES]).then { [it.path, it.anchor_text, it.pages] }
end
