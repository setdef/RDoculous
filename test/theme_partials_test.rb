# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

require_relative "test_helper"

class ThemePartialsTest < Minitest::Test
  Store = Struct.new(:all_classes_and_modules)

  def test_renders_a_partial_that_rdoculous_doesn_t_change_as_aliki_has_it = assert_equal ["_footer.rhtml"], partials(%w[Shop]).rendering("_footer.rhtml")

  def test_renders_rdoculous_s_bar_and_script_in_place_of_aliki_s_header = assert_equal ["#{RDoculous::Theme::FOLDER}/_bar.rhtml", "#{RDoculous::Theme::FOLDER}/_user_content.rhtml", "#{RDoculous::Theme::FOLDER}/_untitled_index.rhtml"], partials(%w[Shop]).rendering("_header.rhtml")

  def test_renders_nothing_for_the_sidebar_s_button_which_the_bar_has = assert_empty partials(%w[Shop]).rendering("_sidebar_toggle.rhtml")

  def test_renders_the_actions_around_aliki_s_table_of_contents = assert_equal ["#{RDoculous::Theme::FOLDER}/_aside.rhtml"], partials(%w[Shop]).rendering("_aside_toc.rhtml")

  def test_renders_rdoculous_s_lists_of_pages_in_place_of_aliki_s = assert_equal ["#{RDoculous::Theme::FOLDER}/_sidebar_pages.rhtml"], partials(%w[Shop]).rendering("_sidebar_pages.rhtml")

  def test_renders_rdoculous_s_list_of_classes_when_the_store_has_any = assert_equal ["#{RDoculous::Theme::FOLDER}/_sidebar_classes.rhtml"], partials(%w[Shop]).rendering("_sidebar_classes.rhtml")

  def test_renders_nothing_for_aliki_s_list_of_classes_when_the_store_has_none = assert_empty partials([]).rendering("_sidebar_classes.rhtml")

  def test_changes_the_same_partials_whether_or_not_the_store_has_classes = assert_equal partials(%w[Shop]).rendering("_header.rhtml"), partials([]).rendering("_header.rhtml")

  private def partials(classes) = RDoculous::Theme::Partials.of(Store.new(classes))
end
