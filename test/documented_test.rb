# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

require_relative "test_helper"

class DocumentedTest < Minitest::Test
  Version = Data.define(:all, :sources) do
    include RDoculous::Documented

    def listed = all.keys
    def read(paths) = all.slice(*paths)
  end

  TEA = %(spec.summary = "Sells tea.")

  def test_has_the_summary_of_the_gemspec_at_the_project_s_root = assert_equal "Sells tea.", summary({ "README.md" => "# Shop\n", "shop.gemspec" => TEA, "vendor/cup.gemspec" => %(spec.summary = "Holds tea.") })

  def test_has_no_summary_with_several_gemspecs_at_the_root = assert_nil summary({ "shop.gemspec" => TEA, "shop-cups.gemspec" => TEA })

  def test_has_no_summary_without_a_gemspec = assert_nil summary({ "README.md" => "# Shop\n" })

  def test_has_no_summary_from_a_gemspec_that_the_settings_exclude = assert_nil summary({ "shop.gemspec" => TEA }, excluded: [RDoculous::PathPattern.new(text: "*.gemspec")])

  private def summary(files, **) = Version.new(files, RDoculous::Sources.new(main_page: RDoculous::MainPage::DEFAULT, **)).summary
end
