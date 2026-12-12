# frozen_string_literal: true

require_relative "test_helper"

class TitleTrimTest < Minitest::Test
  # The rows of the table "Trimmed titles" in setdef/RDoculous#52.
  def test_trims_a_word_that_repeats_its_group_s_title_in_the_singular = assert_equal "BarChart", trim("BarChart Widget", "Widgets")

  def test_trims_a_leading_word = assert_equal "Gallery", trim("Widget Gallery", "Widgets")

  def test_keeps_a_title_that_is_only_the_repeated_word = assert_equal "Widget", trim("Widget", "Widgets")

  def test_trims_only_the_whole_repeated_phrase = assert_equal "Command Line", trim("Command Line Parser", "Parsers")

  def test_trims_a_multi_word_group_title_as_a_phrase = assert_equal "Windows", trim("Windows Command Line", "Command Lines")

  def test_keeps_a_title_that_repeats_nothing = assert_equal "Weather App", trim("Weather App", "Tools")

  def test_trims_the_title_of_the_examples_section = assert_equal "Login Form", trim("Login Form Example", "Apps")

  def test_trims_whatever_the_case = assert_equal "Weather", trim("Weather COMMAND line", "Command lines")

  def test_trims_the_plural_too = assert_equal "Gallery", trim("Widgets Gallery", "Widget")

  def test_trims_the_examples_section_s_title_in_an_untitled_group = assert_equal "Login Form", RDoculous::TitleTrim.of([]).trim("Example Login Form")

  def test_keeps_a_title_that_is_only_repeated_words = assert_equal "Widget Example", trim("Widget Example", "Widgets")

  def test_trims_repeated_words_at_both_ends_in_turn = assert_equal "Gallery", trim("Example Widget Gallery Examples", "Widgets")

  def test_keeps_the_spaces_inside_a_title_as_the_heading_wrote_them = assert_equal "Weather  App", trim("Weather  App  Example", "Tools")

  private def trim(title, group) = RDoculous::TitleTrim.of([group]).trim(title)
end
