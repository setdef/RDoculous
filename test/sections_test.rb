# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

require_relative "test_helper"
require_relative "support/written_settings"

class SectionsTest < Minitest::Test
  README = RDoculous::Page.new(path: "docs/README_md.html", title: "Docs", file: "docs/README.md")
  HOW_TO = RDoculous::Page.new(path: "docs/how-to/release_md.html", title: "Release", file: "docs/how-to/release.md")
  ROLES = RDoculous::Page.new(path: "docs/contributors/roles_md.html", title: "Roles", file: "docs/contributors/roles.md")
  NOTES = RDoculous::Page.new(path: "NOTES_md.html", title: "Notes", file: "NOTES.md")

  PAGES = [README, HOW_TO, ROLES, NOTES].freeze

  def test_lists_every_page_in_one_pages_section_without_sections = assert_equal [["Pages", [], PAGES]], listed(RDoculous::Sections::DEFAULT)

  def test_lists_the_sections_in_the_order_given = assert_equal ["Contributors", "How To", "Pages"], titles(sections(%w[docs/contributors/** docs/how-to/**]))

  def test_lists_a_page_in_the_first_section_whose_pattern_covers_it = assert_equal [["Contributors", [ROLES]], ["Guides", [README, HOW_TO]], ["Pages", [NOTES]]], held(sections(["docs/contributors/**", "docs/**"], titles: [nil, "Guides"]))

  def test_lists_the_pages_no_section_holds_in_a_pages_section_after_them = assert_equal [["How To", [HOW_TO]], ["Pages", [README, ROLES, NOTES]]], held(sections(%w[docs/how-to/**]))

  def test_lists_the_pages_no_other_section_holds_in_the_section_without_a_pattern = assert_equal [["Learn More", [README, ROLES, NOTES]], ["How To", [HOW_TO]]], held(RDoculous::Sections.new(all: [catch_all, *sections(%w[docs/how-to/**]).all]))

  def test_leaves_out_a_section_that_holds_no_page = assert_equal ["How To", "Pages"], titles(sections(%w[docs/tutorials/** docs/how-to/**]))

  def test_lists_a_section_given_twice_once = assert_equal ["How To", "Pages"], titles(sections(%w[docs/how-to/** docs/how-to/**]))

  def test_lists_a_file_of_a_type_of_the_section_whose_pattern_covers_it = assert_equal [true, false], %w[demos/cart.rb demos/cart.js].map { listing.lists_file?(it) }

  def test_lists_a_file_by_the_types_of_the_first_section_whose_pattern_covers_it = assert_equal false, listing.lists_file?("demos/drafts/cart.rb")

  def test_lists_a_file_no_section_covers_by_the_types_of_the_catch_all_section = assert_equal [true, false], %w[test/cart_test.rb test/cart.js].map { listing.lists_file?(it) }

  def test_lists_a_file_of_the_reference_of_a_type_of_its_section_as_any_file = assert_equal [true, true, true], %w[lib/shop/cart.rb sig/shop.rbs test/cart_test.rb].map { reference_listing.lists_file?(it) }

  def test_lists_no_markdown_or_rdoc_file_whatever_the_types = assert_equal [false, false, false, true], %w[docs/guide.md README.rdoc demos/README.md test/cart_test.rb].map { page_listing.lists_file?(it) }

  def test_lists_no_file_without_sections = assert_equal false, RDoculous::Sections::DEFAULT.lists_file?("demos/cart.rb")

  def test_references_a_file_by_the_rules_of_the_first_section_whose_pattern_covers_it = assert_equal [false, true, true], %w[demos/cart.rb demos/shop/cart.rb lib/cart.rb].map { quiet.reference?(it) }

  def test_references_a_file_no_section_covers_by_the_rules_of_the_catch_all_section = assert_equal [true, false], %w[demos/shop/cart.rb lib/cart.rb].map { RDoculous::Sections.new(all: [*quiet.all, RDoculous::CatchAllSection.new(title: "Code", file_rules: QUIET)]).reference?(it) }

  def test_selects_a_markdown_or_rdoc_file_that_a_section_s_pattern_covers = assert_equal [true, true, false, false], %w[demos/README.md demos/drafts/notes.rdoc demos/notes.txt test/README.md].map { listing.selects?(it) }

  def test_selects_a_file_that_a_section_lists_by_its_type = assert_equal [true, false], %w[demos/cart.rb demos/drafts/cart.rb].map { listing.selects?(it) }

  def test_names_a_file_by_a_pattern_of_the_section_that_holds_it = assert_equal [[true, false], [false, false]], [%w[docs/.draft.md docs], %w[docs docs/.draft.md]].map { |patterns| %w[docs/.draft.md .github/a.md].map { |path| sections(patterns).names?(path) } }

  def test_names_a_file_by_the_pattern_of_a_group_in_the_section_that_holds_it = assert_equal [true, false], %w[docs/.drafts/a.md docs/.old/a.md].map { |path| WrittenSettings.of(%(section "Docs" path="docs" {\n  group "Drafts" path="docs/.drafts/**"\n}\n)).sidebar.sections.names?(path) }

  def test_selects_no_markdown_file_without_a_section_with_a_pattern = assert_equal [false, false], [RDoculous::Sections::DEFAULT, RDoculous::Sections.new(all: [catch_all])].map { it.selects?("docs/guide.md") }

  def test_selects_a_markdown_file_that_a_group_of_the_section_without_a_pattern_covers = assert_equal [true, false], %w[proofs/README.md test/README.md].map { RDoculous::Sections.new(all: [RDoculous::CatchAllSection.new(title: "Learn More", groups: RDoculous::Holders.new(all: [RDoculous::Section.new(title: "Proofs", pattern: RDoculous::PathPattern.new(text: "proofs/**"))]))]).selects?(it) }

  private def listing
    ruby = RDoculous::FileTypes.new(extensions: %w[.rb])
    RDoculous::Sections.new(all: [
      RDoculous::Section.new(title: nil, pattern: RDoculous::PathPattern.new(text: "demos/drafts/**")),
      RDoculous::Section.new(title: nil, pattern: RDoculous::PathPattern.new(text: "demos/**"), file_rules: RDoculous::FileRules.new(listed: ruby)),
      RDoculous::CatchAllSection.new(title: "Learn More", file_rules: RDoculous::FileRules.new(listed: ruby)),
    ])
  end

  QUIET = RDoculous::FileRules.new(referenced: RDoculous::FileTypes::NONE)

  # The code in demos/shop is in the reference, and the rest in demos isn't.
  private def quiet = RDoculous::Sections.new(all: [
    RDoculous::Section.new(title: nil, pattern: RDoculous::PathPattern.new(text: "demos/shop/**")),
    RDoculous::Section.new(title: nil, pattern: RDoculous::PathPattern.new(text: "demos/**"), file_rules: QUIET),
  ])

  private def reference_listing = RDoculous::Sections.new(all: [RDoculous::CatchAllSection.new(title: "Code", file_rules: RDoculous::FileRules.new(listed: RDoculous::FileTypes.new(extensions: %w[.rb .rbs])))])

  private def page_listing = RDoculous::Sections.new(all: [RDoculous::CatchAllSection.new(title: "Code", file_rules: RDoculous::FileRules.new(listed: RDoculous::FileTypes.new(extensions: %w[.md .rdoc .rb])))])

  private def sections(patterns, titles: []) = RDoculous::Sections.new(all: patterns.each_with_index.map { |pattern, index| RDoculous::Section.new(title: titles[index], pattern: RDoculous::PathPattern.new(text: pattern)) })

  private def catch_all = RDoculous::CatchAllSection.new(title: "Learn More")

  private def listed(sections) = sections.folders(PAGES).map { [it.anchor_text, it.path, it.pages] }

  private def held(sections) = sections.folders(PAGES).map { [it.anchor_text, it.pages] }

  private def titles(sections) = sections.folders(PAGES).map(&:anchor_text)
end
