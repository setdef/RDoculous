# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

require_relative "test_helper"

class HiddenNamesTest < Minitest::Test
  def test_has_the_names_of_the_folders_and_the_file_that_start_with_a_dot = assert_equal [%w[.config .env], []], %w[.config/shop/.env docs/guide.v2.md].map { RDoculous::HiddenNames.of(it).names }

  def test_has_the_path_and_the_folders_that_have_each_hidden_name = assert_equal [%w[docs/.old/a/b.md docs/.old/a docs/.old], %w[docs/.new.md]], %w[docs/.old/a/b.md docs/.new.md].map { |path| RDoculous::HiddenNames.places(path).map(&:to_s) }
end
