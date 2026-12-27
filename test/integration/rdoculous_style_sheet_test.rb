# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

require_relative "../test_helper"

class RDoculousStyleSheetTest < Minitest::Test
  ALIKI = File.join(Gem.loaded_specs.fetch("rdoc").full_gem_path, "lib/rdoc/generator/template/aliki", RDoculous::Theme::ALIKI_STYLE_SHEET)

  def test_lays_out_the_front_page_without_aliki_s_grid = assert_match(/body\.rdoculous-front-page\s*\{\s*display:\s*block;/, rdoculous)

  def test_colors_the_scopes_of_a_highlighted_block_with_aliki_s_colors = assert_match(/main \.hl-string\s*\{\s*color:\s*var\(--code-green\)/, rdoculous)

  def test_fits_an_image_to_the_width_of_the_page = assert_match(/main img\s*\{[^}]*max-width:\s*100%[^}]*height:\s*auto/m, rdoculous)

  def test_fits_a_video_to_the_width_of_the_page = assert_match(/main video\s*\{[^}]*max-width:\s*100%[^}]*height:\s*auto/, rdoculous)

  def test_fits_a_diagram_to_the_width_of_the_page = assert_match(/\.rdoculous-diagram svg\s*\{[^}]*max-width:\s*100%/, rdoculous)

  # Aliki's button takes its padding, its icon, and its distance from the corner.
  def test_keeps_a_strip_beside_a_block_of_code_for_aliki_s_copy_button
    assert_match(/^\.code-block-wrapper\s*\{\s*padding-right:\s*3rem/, rdoculous)
    assert_match(/^\.copy-code-button\s*\{\s*position:\s*absolute;\s*top:\s*var\(--space-2\);\s*right:\s*var\(--space-2\);\s*padding:\s*var\(--space-2\)/, File.read(ALIKI))
  end

  def test_leaves_the_punctuation_of_a_highlighted_block_in_the_text_s_color = refute_match(/\.hl-punctuation/, rdoculous)

  def test_repeats_aliki_s_header_height_in_the_phone_layout
    aliki = File.read(ALIKI)[/--layout-header-height:\s*([^;]+);/, 1]
    assert_equal aliki, rdoculous[/--rdoculous-header-row:\s*([^;]+);/, 1]
  end

  def test_wraps_the_title_in_the_header
    brand = rdoculous[/^header\.top-navbar \.navbar-brand\s*\{[^}]*\}/]

    assert_match(/white-space:\s*normal/, brand)
    assert_match(/line-clamp:\s*3/, brand)
  end

  def test_leaves_the_title_aliki_s_size = refute(rdoculous.scan(/\.navbar-brand\s*\{([^}]*)\}/).flatten.any? { it.include?("font-size") })

  # Aliki's sizes are in rem, of 16 pixels, and its header has a border of one.
  def test_fits_three_lines_of_the_title_into_aliki_s_header = [/^/, /^  /].each { |start| assert_operator 3 * line(/#{start}header\.top-navbar \.navbar-brand\s*\{[^}]*\}/), :<=, height - 1 }

  def test_never_cuts_the_title_on_a_phone = assert_match(/^  \.rdoculous-bar:has\(\.rdoculous-versions\) \.navbar-brand\s*\{[^}]*display:\s*block[^}]*overflow:\s*visible/, rdoculous)

  # The height of a line of the title in pixels, under the rule that +rule+
  # matches in each style sheet.
  private def line(rule)
    size = File.read(ALIKI)[rule][/font-size:\s*var\((--[\w-]+)\)/, 1]
    File.read(ALIKI)[/#{size}:\s*([\d.]+)rem/, 1].to_f * 16 * rdoculous[rule][/line-height:\s*([\d.]+)/, 1].to_f
  end

  private def height = File.read(ALIKI)[/--layout-header-height:\s*(\d+)px/, 1].to_i

  private def rdoculous = File.read(RDoculous::Theme::STYLESHEET)
end
