# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

require_relative "test_helper"

class SettingPlacesTest < Minitest::Test
  ALONE = "name \"Shop\"\nmain-page \"a.md\"\nexclude \"a\"\nhide \"a\"\nsection \"A\"\ncall \"a\" \"b\"\ntags \"v*\"\nversions \"major\"\noldest-version \"1\"\nroot \"index\"\ncheck-links #true\ntheme \"folio\"\nstyle-sheet \"a.css\"\nversion-index \"a.erb\"\ncanonical-root \"https://example.com/\"\n"

  def test_a_project_s_file_can_have_every_setting_but_the_template_of_a_list = assert_equal ["gem-index is the template of a list of gems, and this file has no gems setting"], faults(RDoculous::SettingPlaces::OfAProject, "#{ALONE}gem-index \"a.erb\"\n")

  def test_a_set_s_file_has_the_settings_about_one_gem_only_in_the_block = assert_equal(
    %w[main-page exclude hide section call tags versions oldest-version root check-links].map { "#{it} is about one gem, so it goes inside the block of gems, or in the gem's file" },
    faults(RDoculous::SettingPlaces::OfAProject, "#{ALONE}gem-index \"a.erb\"\ngems \"gems/*\" {\n  tags \"v*\"\n}\n")
  )

  def test_a_gem_s_file_can_t_have_a_set_s_settings = assert_equal(
    %w[gems gem-index].map { "#{it} is about a whole set of gems, and this file is one gem's, so it goes in the set's file" },
    faults(RDoculous::SettingPlaces::OF_THE_SET, "#{ALONE}gems \"gems/*\"\ngem-index \"a.erb\"\n")
  )

  private def faults(places, text) = places.faults(Ferro::Kdl::KdlDocument.parse(text)).map(&:message)
end
