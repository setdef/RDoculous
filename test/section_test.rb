# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

require_relative "test_helper"
require_relative "support/by_path"

class SectionTest < Minitest::Test
  HOW_TO = RDoculous::Page.new(path: "docs/how-to/release_md.html", title: "Release", file: "docs/how-to/release.md")
  REFERENCE = RDoculous::Page.new(path: "docs/reference/cli_md.html", title: "CLI", file: "docs/reference/cli.md")
  ROLES = RDoculous::Page.new(path: "docs/contributors/roles_md.html", title: "Roles", file: "docs/contributors/roles.md")
  TOOLS = RDoculous::Page.new(path: "docs/contributors/tools/rake_md.html", title: "Rake", file: "docs/contributors/tools/rake.md")

  def test_covers_a_file_its_pattern_covers_by_its_path = assert_equal [true, false], %w[docs/contributors/tools/rake.rb docs/how-to/release.rb].map { section("docs/contributors/**").covers?(it) }

  def test_selects_each_markdown_or_rdoc_file_it_holds_and_each_file_of_its_types = assert_equal [true, true, true, false], %w[demos/README.md demos/notes.rdoc demos/app.rb demos/app.js].map { RDoculous::Section.new(title: nil, pattern: RDoculous::PathPattern.new(text: "demos/**"), file_rules: RDoculous::FileRules.new(listed: RDoculous::FileTypes::RUBY)).selects?(it) }

  def test_has_its_pattern_and_those_of_its_groups = assert_equal %w[docs docs/.drafts/**], section("docs", groups: [section("docs/.drafts/**")]).patterns.map(&:text)

  def test_lists_no_file_by_default = assert_equal RDoculous::FileTypes::NONE, section("docs/**").file_rules.listed

  def test_doesn_t_catch_all = assert_equal false, section("docs/**").catch_all?

  def test_has_its_title_as_written_as_its_anchor_text = assert_equal "How-to guides", section("docs/how-to/**", title: "How-to guides").anchor_text

  def test_takes_its_anchor_text_from_its_pattern_without_a_title = assert_equal %w[Contributors App], %w[docs/contributors/** demos/app_*].map { section(it).anchor_text }

  def test_leaves_out_the_whole_folders_before_its_pattern_s_first_wildcard = assert_equal %w[docs contributors], section("docs/contributors/**").folder([ROLES, TOOLS]).path

  def test_keeps_the_folders_after_its_pattern_s_first_wildcard = assert_equal [%w[docs how-to], %w[docs reference]], section("docs/{how-to,reference}/**").folder([HOW_TO, REFERENCE]).folders.map(&:path)

  def test_keeps_a_folder_only_part_of_whose_name_comes_before_the_first_wildcard = assert_equal %w[docs], section("docs/contributor*").folder([ROLES, TOOLS]).path

  def test_leaves_out_the_folders_of_a_file_it_names_whole = assert_equal [[%w[docs how-to], [HOW_TO]]], [section("docs/how-to/release.md").folder([HOW_TO])].map { [it.path, it.own_pages] }

  def test_has_a_folder_that_doesn_t_catch_all = refute_predicate section("docs/**").folder([HOW_TO]), :catch_all?

  def test_calls_its_folder_by_its_anchor_text = assert_equal "For Contributors", section("docs/contributors/**", title: "For Contributors").folder([ROLES]).anchor_text

  def test_gathers_the_pages_its_groups_list_into_them = assert_equal [[["Tools", [TOOLS]]], [ROLES]], section("docs/contributors/**", groups: [section("docs/contributors/tools/**")]).folder([ROLES, TOOLS]).then { |folder| [folder.groups.map { [it.anchor_text, it.pages] }, folder.pages] }

  def test_names_its_folders_by_its_naming = assert_equal ["docs/how-to"], RDoculous::Section.new(title: "Docs", pattern: RDoculous::PathPattern.new(text: "docs/**"), naming: ByPath).folder([HOW_TO]).folders.map(&:anchor_text)

  private def section(pattern, title: nil, groups: []) = RDoculous::Section.new(title:, pattern: RDoculous::PathPattern.new(text: pattern), groups: RDoculous::Holders.new(all: groups))
end
