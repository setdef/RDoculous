# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

require_relative "test_helper"
require_relative "support/parts"

class LookTest < Minitest::Test
  Restyled = Class.new(RDoculous::Theme) do
    def self.style_sheets = %w[/themes/restyled.css]
    def self.head_links(docs) = RDoculous::Theme::HeadLinks.new(scheme_scripts: [], style_sheets: [docs.join("restyled.css")])
  end

  def test_renders_with_rdoculous_s_theme_and_no_other_style_sheet_by_default = assert_equal RDoculous::Theme::Style.new(theme: RDoculous::Theme, sheets: []), look.style

  def test_makes_the_factory_of_the_theme_its_style_names = assert_equal Restyled, look(theme: Restyled).factory(Parts.docs).theme

  def test_has_rdoc_copy_the_theme_s_style_sheet_then_the_project_s = assert_equal(
    ["--template-stylesheets", "/themes/restyled.css", "--template-stylesheets", "/sheets/custom.css"],
    look(theme: Restyled, sheets: ["/sheets/custom.css"]).arguments(Parts.docs).drop(2)
  )

  def test_keeps_nothing_beside_the_versions_with_rdoculous_s_theme = assert_empty look.beside_versions

  def test_has_rdoc_copy_only_the_project_s_style_sheets_for_a_theme_that_keeps_its_own_beside_the_versions = assert_equal(
    ["--template-stylesheets", "/sheets/custom.css"],
    look(theme: RDoculous::Theme::Folio, sheets: ["/sheets/custom.css"]).arguments(Parts.docs).drop(2)
  )

  def test_links_the_theme_s_style_sheets_then_the_project_s = assert_equal %w[v1.2/css/rdoc.css v1.2/rdoculous.css v1.2/custom.css], style(RDoculous::Theme).head_links(RDoculous::SiteFolder.new(["v1.2"])).style_sheets

  def test_links_the_style_sheets_of_the_theme_it_names = assert_equal %w[restyled.css custom.css], style(Restyled).head_links(RDoculous::SiteFolder::ROOT).style_sheets

  # Aliki's dark colors are under an attribute that only a script can set.
  def test_links_aliki_s_color_scheme_script_from_the_folder_of_the_docs = assert_equal %w[v1.2/js/theme-toggle.js], style(RDoculous::Theme).head_links(RDoculous::SiteFolder.new(["v1.2"])).scheme_scripts

  def test_links_no_color_scheme_script_for_a_theme_whose_style_sheets_follow_the_system = [RDoculous::Theme::Folio, RDoculous::Theme::Kumiko].each do |theme|
    assert_empty style(theme).head_links(RDoculous::SiteFolder.new(["v1.2"])).scheme_scripts, theme.basename
  end

  def test_copies_the_project_s_style_sheets_where_the_block_says = assert_equal %w[/site/custom.css], style(RDoculous::Theme).copied { |sheets| sheets.map { it.sub("/sheets", "/site") } }.sheets

  def test_brands_a_site_with_one_version_with_its_whole_title = assert_equal "Shop v1.2.3", look.brand("Shop v1.2.3")

  def test_brands_a_site_with_a_switcher_with_the_project_s_name = assert_equal "Shop", look(versions: 2).brand("Shop v1.2.3")

  private def style(theme, sheets = ["/sheets/custom.css"]) = RDoculous::Theme::Style.new(theme:, sheets:)

  private def look(versions: 1, **style)
    version = Parts::Version.new
    switcher = RDoculous::Switcher.new(versions: Array.new(versions, version), latest: version, current: version)
    style.empty? ? RDoculous::Theme::Look.new(project: RDoculous::ProjectName.at("shop", "Shop"), switcher:) : RDoculous::Theme::Look.new(project: RDoculous::ProjectName.at("shop", "Shop"), switcher:, style: style(style.fetch(:theme), style.fetch(:sheets, [])))
  end
end
