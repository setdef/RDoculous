# frozen_string_literal: true

require_relative "../test_helper"
require_relative "../support/text_colors"

class TextColorsOfThemesTest < Minitest::Test
  # WCAG 2.2's contrast of text at level AAA, which each theme meets where it
  # can, and at level AA, which it meets everywhere.
  AAA = 7.0
  AA = 4.5

  # The text colors that meet AA and fall short of AAA, each with the reason
  # it can't meet AAA.
  AA_ONLY = {
    # Folio marks where the reader stands in its tint, and sets a link in a
    # darker blue, so that a reader tells the two apart. Of folio's text, only
    # the member a link led to is in the tint.
    "folio-tint" => AA,
  }.freeze

  # The rule of each theme for a ground that holds a page's content, whose
  # content takes the text colors and grounds that rule redefines.
  CONTENT_GROUNDS = { RDoculous::Theme::Kumiko => ".kumiko .markdown-alert-caution" }.freeze

  THEMES = [RDoculous::Theme::Folio, RDoculous::Theme::Kumiko].freeze

  def test_each_theme_s_text_colors_meet_their_contrast_on_every_ground_in_both_schemes = THEMES.each do |theme|
    shortfalls = measured(theme).filter_map do |(text, ground, scheme), ratio|
      required = AA_ONLY.fetch(text, AAA)
      format("%s on %s is %.2f:1 in the %s scheme, short of %.1f:1", text, ground, ratio, scheme, required) if ratio < required
    end

    assert_empty shortfalls, theme.basename
  end

  def test_a_ground_that_holds_content_gives_that_content_text_colors_that_meet_their_contrast_in_both_schemes = CONTENT_GROUNDS.each do |theme, selector|
    rules = TextColors::StyleSheet.read("#{theme.folder}/#{theme.basename}.css").rules
    palette = TextColors::Palette.of(rules)
    shortfalls = TextColors.inside(rules, palette, selector).product(TextColors::SCHEMES).filter_map do |(text, ground), scheme|
      format("%s on %s is %.2f:1 in the %s scheme", text, ground, palette.contrast(text, ground, scheme), scheme) if palette.contrast(text, ground, scheme) < AAA
    end

    assert_empty shortfalls, selector
  end

  def test_each_text_color_that_meets_only_aa_falls_short_of_aaa_somewhere = AA_ONLY.each_key do |text|
    assert(THEMES.any? { |theme| measured(theme).any? { |(color, _), ratio| color == text && ratio < AAA } }, text)
  end

  private def measured(theme)
    rules = TextColors::StyleSheet.read("#{theme.folder}/#{theme.basename}.css").rules
    palette = TextColors::Palette.of(rules)
    TextColors.pairs(rules, palette).product(TextColors::SCHEMES).to_h { |(text, ground), scheme| [[text, ground, scheme], palette.contrast(text, ground, scheme)] }
  end
end
