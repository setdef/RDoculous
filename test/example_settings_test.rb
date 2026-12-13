# frozen_string_literal: true

require_relative "test_helper"

class ExampleSettingsTest < Minitest::Test
  # The rows of the table "What a pattern matches" in setdef/RDoculous#52.
  MATCHES = {
    "app_*" => [%w[app_all_events], %w[apps/todo]],
    "apps/*" => [%w[apps/todo apps/chat-app], %w[apps/todo/lib]],
    "apps/*-app" => [%w[apps/chat-app], %w[apps/chat]],
    "*/example--" => [%w[weird/example--], %w[weird/example--x]],
    "*/example--*" => [%w[weird/example-- weird/example--x], []],
  }.freeze

  def test_matches_an_example_s_path_from_examples_as_the_table_says = MATCHES.each do |pattern, (matched, unmatched)|
    assert_equal [matched, []], [matched, unmatched].map { |paths| paths.select { RDoculous::ExamplePattern.new(text: pattern).match?(it) } }, pattern
  end

  def test_names_a_pattern_by_its_fixed_text = assert_equal %w[app_ widgets/ apps/ */example--], %w[app_* widgets/* apps/*-app */example--].map { RDoculous::ExamplePattern.new(text: it).name }

  def test_titles_each_group_of_a_pattern_by_its_fixed_text = assert_equal(
    [["Apps", %w[app_chat app_todo]], ["Widgets", %w[widgets/bar]], [nil, %w[cart]]],
    groups(%(examples {\n  group "app_*"\n  group "widgets/*"\n}\n), "app_todo", "app_chat", "widgets/bar", "cart")
  )

  def test_lists_groups_in_the_order_of_the_file = assert_equal ["Widgets", "App"], groups(%(examples {\n  group "widgets/*"\n  group "app_*"\n}\n), "app_todo", "widgets/bar").map(&:first)

  def test_puts_an_example_under_the_first_group_that_matches_it = assert_equal [["App", %w[app_todo]]], groups(%(examples {\n  group "app_*"\n  group "app_t*"\n}\n), "app_todo")

  def test_lists_a_group_whose_pattern_the_file_repeats_once = assert_equal [["App", %w[app_todo]]], groups(%(examples {\n  group "app_*"\n  group "app_*"\n}\n), "app_todo")

  def test_leaves_out_a_group_that_matches_no_example = assert_equal [[nil, %w[cart]]], groups(%(examples {\n  group "app_*"\n}\n), "cart")

  def test_groups_by_folder_without_a_group = assert_equal [["Apps", %w[apps/chat apps/todo]]], groups(%(examples trim-titles=#false\n), "apps/todo", "apps/chat")

  def test_trims_titles_by_default = assert_equal ["Login Form"], titles("", "apps/login" => "Login Form Example")

  def test_keeps_titles_whole_when_the_settings_turn_trimming_off = assert_equal ["Login Form Example"], titles(%(examples trim-titles=#false\n), "apps/login" => "Login Form Example")

  def test_trims_titles_when_the_settings_turn_trimming_on = assert_equal ["Login Form"], titles(%(examples trim-titles=#true\n), "apps/login" => "Login Form Example")

  def test_gives_the_defaults_without_an_examples_setting = assert_equal RDoculous::ExampleSettings::DEFAULT, settings("")

  def test_lists_the_examples_without_a_setting_as_an_empty_examples_setting_does = assert_equal settings(%(examples\n)), RDoculous::ExampleSettings::DEFAULT

  private def settings(text) = RDoculous::Settings.of(Ferro::Kdl::KdlDocument.parse(text)).examples

  private def section(text, files) = RDoculous::ExamplesSection.of(files, settings(text))

  private def groups(text, *folders) = section(text, folders.to_h { ["examples/#{it}/README.md", "# #{it}\n"] }).then { |section| section.groups.map { [it.title, it.examples.map(&:path).sort] } }

  private def titles(text, headings) = section(text, headings.to_h { |folder, heading| ["examples/#{folder}/README.md", "# #{heading}\n"] }).then { |section| section.groups.flat_map { it.listed(section.trimming).map(&:title) } }
end
