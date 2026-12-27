# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

require_relative "test_helper"

class StemTest < Minitest::Test
  def test_has_the_names_before_the_first_wildcard = assert_equal [%w[docs contributors], %w[docs], %w[demos app_], %w[docs contributors]], %w[docs/contributors/** docs/{how-to,reference}/** demos/app_* docs/contributors].map { stem(it).names }

  def test_has_every_name_of_a_pattern_that_starts_with_a_wildcard = assert_equal %w[** README.md], stem("**/README.md").names

  def test_has_the_whole_folders_before_the_first_wildcard = assert_equal [%w[docs contributors], %w[docs], %w[demos], %w[docs], []], %w[docs/contributors/** docs/{how-to,reference}/** demos/app_* docs/contributors **/README.md].map { stem(it).folders }

  def test_has_no_folder_after_a_wildcard_that_the_pattern_starts_with = assert_empty stem("*/docs/**").folders

  private def stem(pattern) = RDoculous::PathPattern.new(text: pattern).stem
end
