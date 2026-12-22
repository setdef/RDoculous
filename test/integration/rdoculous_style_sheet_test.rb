# frozen_string_literal: true

require_relative "../test_helper"

# ThemeTest checks that every page links this style sheet and that a site has
# it as it is here, so these tests read it without building a site.
class RDoculousStyleSheetTest < Minitest::Test
  ALIKI = File.join(Gem.loaded_specs.fetch("rdoc").full_gem_path, "lib/rdoc/generator/template/aliki", RDoculous::Theme::ALIKI_STYLE_SHEET)

  def test_lays_out_the_front_page_without_aliki_s_grid = assert_match(/body\.rdoculous-front-page\s*\{\s*display:\s*block;/, rdoculous)

  def test_colors_the_scopes_of_a_highlighted_block_with_aliki_s_colors = assert_match(/main \.hl-string\s*\{\s*color:\s*var\(--code-green\)/, rdoculous)

  def test_fits_an_image_to_the_width_of_the_page = assert_match(/main img\s*\{[^}]*max-width:\s*100%[^}]*height:\s*auto/m, rdoculous)

  def test_fits_a_video_to_the_width_of_the_page = assert_match(/main video\s*\{[^}]*max-width:\s*100%[^}]*height:\s*auto/, rdoculous)

  def test_fits_a_diagram_to_the_width_of_the_page = assert_match(/\.rdoculous-diagram svg\s*\{[^}]*max-width:\s*100%/, rdoculous)

  def test_leaves_the_punctuation_of_a_highlighted_block_in_the_text_s_color = refute_match(/\.hl-punctuation/, rdoculous)

  # rdoculous.css repeats Aliki's header height for the phone layout, which
  # adds a row under it, so a move of Aliki's height has to reach the repeat.
  def test_repeats_aliki_s_header_height_in_the_phone_layout
    aliki = File.read(ALIKI)[/--layout-header-height:\s*([^;]+);/, 1]
    assert_equal aliki, rdoculous[/--rdoculous-header-row:\s*([^;]+);/, 1]
  end

  # The header's title sits in the sidebar's column, which is 300 pixels wide
  # on a desktop, so a long name wraps there as it does on a phone.
  def test_wraps_the_title_in_the_header_at_every_width
    brand = rdoculous[/^header\.top-navbar \.navbar-brand\s*\{[^}]*\}/]

    assert_match(/white-space:\s*normal/, brand)
    assert_match(/line-clamp:\s*3/, brand)
  end

  private def rdoculous = File.read(RDoculous::Theme::STYLESHEET)
end
