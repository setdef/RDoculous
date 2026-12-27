# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

require_relative "../test_helper"

# What keeps the front page's text in a window 320 pixels wide, the width that
# WCAG 2.2's Reflow sets. The default theme's page breaks a long word through
# Aliki's rule for its body.
class FrontPageStyleSheetsTest < Minitest::Test
  # A project's name and a version's can each be one word wider than the window.
  def test_breaks_a_word_that_is_wider_than_the_window = [RDoculous::Theme::Folio, RDoculous::Theme::Kumiko].each do |theme|
    assert_match(/^body\.rdoculous-front-page \{[^}]*overflow-wrap: anywhere;/, style_sheet(theme), theme.basename)
  end

  # At folio's size for a wider window, "documentation" is wider than the page.
  def test_shrinks_folio_s_heading_on_a_phone = assert_match(
    /^  body\.rdoculous-front-page h1 \{ font-size: 34px; \}/,
    style_sheet(RDoculous::Theme::Folio)[/^@media \(width <= 760px\) \{.*?^\}/m]
  )

  private def style_sheet(theme) = File.read("#{theme.folder}/#{theme.basename}.css")
end
