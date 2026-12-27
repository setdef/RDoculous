# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

require_relative "test_helper"

class ProjectNameTest < Minitest::Test
  Version = Data.define(:rdoc_options)
  Options = Data.define(:title)

  def test_is_the_fallback_without_a_name = assert_equal "tea-shop", project.to_s

  def test_is_the_name_of_the_project_s_folder_without_one_in_the_settings = assert_equal %w[shop Tea], [nil, "Tea"].map { RDoculous::ProjectName.at("/home/tea/shop", it).to_s }

  def test_is_the_title_of_a_version_in_place_of_the_fallback = assert_equal "Tea", titled(project, "Tea")

  def test_is_the_fallback_in_a_version_without_a_title = assert_equal "tea-shop", titled(project, nil)

  def test_is_the_name_that_the_settings_give_whatever_the_title = assert_equal "Shop", titled(project(given: "Shop"), "Tea")

  private def titled(project, title) = project.in(Version.new(Options.new(title))).to_s

  private def project(given: nil) = RDoculous::ProjectName.new(given:, fallback: "tea-shop")
end
