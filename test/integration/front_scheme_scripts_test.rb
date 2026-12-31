# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

require_relative "../test_helper"
require_relative "../support/text_colors"

# The front page reads the choice that a button on a page of the docs stored,
# and no test runs a script, so these compare the text of the two sides.
class FrontSchemeScriptsTest < Minitest::Test
  ALIKI = File.join(Gem.loaded_specs.fetch("rdoc").full_gem_path, "lib/rdoc/generator/template/aliki")

  THEME = RDoculous::Theme::Templated::FOLDER

  def test_reads_the_choice_that_aliki_s_button_stores = assert_equal(
    File.read("#{ALIKI}/js/theme-toggle.js")[/STORAGE_KEY = '([^']+)'/, 1],
    default_script.scan(/localStorage\.getItem\('([^']+)'\)/).flatten.last
  )

  def test_shares_a_choice_between_the_themes = assert_equal(
    [templated_script, default_script].map { it[/localStorage\.getItem\('([^']+)'\)/, 1] },
    [File.read(RDoculous::Theme::SCRIPT), File.read("#{THEME}/theme.js")].map { it[/KEY = '([^']+)'/, 1] }
  )

  def test_reads_the_choice_that_the_templated_themes_button_stores = assert_equal(
    File.read("#{THEME}/theme.js")[/KEY = '([^']+)'/, 1],
    templated_script[/localStorage\.getItem\('([^']+)'\)/, 1]
  )

  # A browser that lets a page store nothing raises on any use of the storage.
  def test_guards_each_read_of_the_storage = [default_script, templated_script].each do |script|
    assert_match(/try \{[^}]*localStorage\.getItem/, script)
  end

  # A browser keeps a page for the Back button and doesn't run its scripts again.
  def test_applies_the_scheme_again_when_the_reader_comes_back = [default_script, templated_script].each do |script|
    assert_includes script, "addEventListener('pageshow', apply);"
  end

  def test_applies_a_choice_again_when_the_reader_comes_back_to_a_templated_version_s_page = assert_includes(
    File.read("#{THEME}/theme.js"), "addEventListener('pageshow', () => apply(stored()));"
  )

  # Aliki's script keeps the button's icon and name to itself, so only a press
  # changes them with the scheme.
  def test_presses_aliki_s_button_when_the_reader_comes_back_after_another_choice = assert_match(
    /addEventListener\('pageshow', \(\) => \{[^}]*if \(choice && choice !== root\.dataset\.theme\) button\.click\(\);/,
    File.read(RDoculous::Theme::SCRIPT)
  )

  # A choice that the front page stored itself would outlast a change of the
  # system's scheme.
  def test_stores_nothing = [default_script, templated_script].each { refute_includes it, "setItem" }

  # A choice counts until a button is pressed again, also when it's the scheme
  # that the reader's system has, which the system can leave.
  def test_keeps_the_scheme_that_a_button_s_press_shows = [RDoculous::Theme::SCRIPT, "#{THEME}/theme.js"].each { refute_includes File.read(it), "removeItem" }

  # Without scripts nothing sets data-theme, under which Aliki has these.
  def test_gives_the_default_theme_aliki_s_dark_colors_without_scripts
    ours = dark_colors(RDoculous::Theme::STYLESHEET, ":root:not([data-theme]):has(> body.rdoculous-front-page)")
    aliki = dark_colors("#{ALIKI}/css/rdoc.css", '[data-theme="dark"]')

    refute_empty ours
    assert_equal aliki.slice(*ours.keys), ours
  end

  private def default_script = File.read(RDoculous::Theme::FRONT_SCHEME_SCRIPT)

  private def templated_script = File.read(RDoculous::Theme::Templated::FRONT_SCHEME_SCRIPT)

  private def dark_colors(sheet, selector) = TextColors::StyleSheet.read(sheet).rules.select { it.selectors == [selector] }.map(&:declarations).reduce({}, :merge).select { |property, _| property.start_with?("--color-") }
end
