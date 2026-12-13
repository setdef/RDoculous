# frozen_string_literal: true

require_relative "test_helper"

class SectionTest < Minitest::Test
  HOW_TO = RDoculous::Page.new(path: "docs/how-to/release_md.html", title: "Release", file: "docs/how-to/release.md")
  REFERENCE = RDoculous::Page.new(path: "docs/reference/cli_md.html", title: "CLI", file: "docs/reference/cli.md")
  ROLES = RDoculous::Page.new(path: "docs/contributors/roles_md.html", title: "Roles", file: "docs/contributors/roles.md")
  TOOLS = RDoculous::Page.new(path: "docs/contributors/tools/rake_md.html", title: "Rake", file: "docs/contributors/tools/rake.md")

  def test_holds_a_page_its_pattern_covers = assert section("docs/contributors/**").holds?(TOOLS)

  def test_holds_no_page_its_pattern_doesn_t_cover = refute section("docs/contributors/**").holds?(HOW_TO)

  def test_covers_a_file_its_pattern_covers_by_its_path = assert_equal [true, false], %w[docs/contributors/tools/rake.rb docs/how-to/release.rb].map { section("docs/contributors/**").covers?(it) }

  def test_has_no_file_types_by_default = assert_equal RDoculous::FileTypes::NONE, section("docs/**").file_types

  def test_is_no_site_of_its_own_unless_the_settings_make_it_standalone = assert_nil section("docs/**").site

  def test_is_a_site_in_the_folders_before_its_pattern_s_first_wildcard_when_standalone = assert_equal RDoculous::Standalone.new(folders: %w[docs], title: "Guides"), RDoculous::Section.new(title: "Guides", pattern: RDoculous::PathPattern.new(text: "docs/{how-to,reference}/**")).standing_alone.site

  def test_doesn_t_catch_all = assert_equal false, section("docs/**").catch_all?

  def test_has_its_title_as_written_as_its_anchor_text = assert_equal "How-to guides", section("docs/how-to/**", title: "How-to guides").anchor_text

  def test_takes_its_anchor_text_from_its_pattern_without_a_title = assert_equal %w[Contributors App], %w[docs/contributors/** demos/app_*].map { section(it).anchor_text }

  def test_leaves_out_the_whole_folders_before_its_pattern_s_first_wildcard = assert_equal %w[docs contributors], section("docs/contributors/**").folder([ROLES, TOOLS]).path

  def test_keeps_the_folders_after_its_pattern_s_first_wildcard = assert_equal [%w[docs how-to], %w[docs reference]], section("docs/{how-to,reference}/**").folder([HOW_TO, REFERENCE]).folders.map(&:path)

  def test_keeps_a_folder_only_part_of_whose_name_comes_before_the_first_wildcard = assert_equal %w[docs], section("docs/contributor*").folder([ROLES, TOOLS]).path

  def test_leaves_out_the_folders_of_a_file_it_names_whole = assert_equal [[%w[docs how-to], [HOW_TO]]], [section("docs/how-to/release.md").folder([HOW_TO])].map { [it.path, it.own_pages] }

  def test_calls_its_folder_by_its_anchor_text = assert_equal "For Contributors", section("docs/contributors/**", title: "For Contributors").folder([ROLES]).anchor_text

  def test_gathers_the_pages_its_groups_list_into_them = assert_equal [[["Tools", [TOOLS]]], [ROLES]], section("docs/contributors/**", groups: [section("docs/contributors/tools/**")]).folder([ROLES, TOOLS]).then { |folder| [folder.groups.map { [it.anchor_text, it.pages] }, folder.pages] }

  private def section(pattern, title: nil, groups: []) = RDoculous::Section.new(title:, pattern: RDoculous::PathPattern.new(text: pattern), groups: RDoculous::Holders.new(all: groups))
end
