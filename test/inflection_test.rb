# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

require_relative "test_helper"

class InflectionTest < Minitest::Test
  def test_drops_each_trailing_separator_of_the_name = assert_equal "Widgets", RDoculous::Inflection.anchor_text("widgets/")

  def test_drops_a_run_of_trailing_separators = assert_equal "Example", RDoculous::Inflection.anchor_text("example--")

  def test_drops_separators_of_more_than_one_kind = assert_equal "Widgets", RDoculous::Inflection.anchor_text("widgets/_")

  def test_names_a_folder_by_its_name_humanized_with_each_word_capitalized = assert_equal "Notes For Contributors", RDoculous::Inflection.anchor_text("notes_for_contributors")

  def test_splits_a_folder_s_name_into_words_at_each_hyphen = assert_equal "Detailed Steps", RDoculous::Inflection.anchor_text("detailed-steps")

  def test_splits_a_folder_s_name_at_hyphens_and_underscores_alike = assert_equal "How To Pay", RDoculous::Inflection.anchor_text("how-to_pay")

  def test_keeps_a_last_word_id_after_a_hyphen = assert_equal "Order Id", RDoculous::Inflection.anchor_text("order-id")

  def test_keeps_a_last_word_id_after_an_underscore = assert_equal "Order Id", RDoculous::Inflection.anchor_text("order_id")
end
