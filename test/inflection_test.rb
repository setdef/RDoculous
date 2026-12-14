# frozen_string_literal: true

require_relative "test_helper"

class InflectionTest < Minitest::Test
  # The rows of the table "Group titles" in setdef/RDoculous#52.
  def test_titles_a_group_of_several_by_its_name_humanized_in_the_plural = assert_equal "Apps", RDoculous::Inflection.title("app_", 7)

  def test_titles_a_group_of_one_without_the_plural = assert_equal "App", RDoculous::Inflection.title("app_", 1)

  def test_drops_each_trailing_separator_of_the_name = assert_equal "Widgets", RDoculous::Inflection.title("widgets/", 2)

  def test_drops_a_run_of_trailing_separators = assert_equal "Example", RDoculous::Inflection.title("example--", 1)

  def test_drops_separators_of_more_than_one_kind = assert_equal "Widgets", RDoculous::Inflection.title("widgets/_", 2)

  def test_splits_a_group_s_name_into_words_at_each_hyphen = assert_equal "Big apps", RDoculous::Inflection.title("big-app_", 2)

  def test_keeps_a_name_already_in_the_plural = assert_equal "Command lines", RDoculous::Inflection.title("command_lines", 2)

  def test_names_a_folder_by_its_name_humanized_with_each_word_capitalized = assert_equal "Notes For Contributors", RDoculous::Inflection.anchor_text("notes_for_contributors")

  # The rows for folders of the table in setdef/RDoculous#123.
  def test_splits_a_folder_s_name_into_words_at_each_hyphen = assert_equal "Detailed Steps", RDoculous::Inflection.anchor_text("detailed-steps")

  def test_splits_a_folder_s_name_at_hyphens_and_underscores_alike = assert_equal "How To Pay", RDoculous::Inflection.anchor_text("how-to_pay")

  def test_keeps_a_last_word_id_after_a_hyphen = assert_equal "Order Id", RDoculous::Inflection.anchor_text("order-id")

  def test_keeps_a_last_word_id_after_an_underscore = assert_equal "Order Id", RDoculous::Inflection.anchor_text("order_id")

  def test_gives_a_phrase_s_singular_and_plural_forms = assert_equal ["Command line", "Command lines"], RDoculous::Inflection.forms("Command lines")
end
