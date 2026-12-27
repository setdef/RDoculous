# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

require_relative "test_helper"
require_relative "support/text_colors"

class TextColorsTest < Minitest::Test
  PALETTE = "--ink: light-dark(#111111, #eeeeee); --ink-2: light-dark(#444444, #aaaaaa); --paper: light-dark(#ffffff, #000000); --fill: light-dark(#f3f3f3, #181818);"

  def test_pairs_a_rule_s_text_color_with_its_own_ground = assert_equal [%w[ink paper]], pairs(":root { #{PALETTE} } .a { color: var(--ink); background: var(--paper); }")

  def test_paints_a_text_color_without_a_ground_on_each_ground_without_a_text_color = assert_equal(
    [%w[ink-2 fill], %w[paper ink]],
    pairs(":root { #{PALETTE} } .a { color: var(--ink-2); } .b { background: var(--fill); } .c { color: var(--paper); background: var(--ink); }")
  )

  def test_paints_every_text_color_on_the_page_s_ground = assert_equal(
    [%w[ink paper], %w[ink-2 paper]],
    pairs(":root { #{PALETTE} } body.a { color: var(--ink); background: var(--paper); } .b { color: var(--ink-2); }")
  )

  def test_paints_a_text_color_on_the_ground_of_a_rule_with_a_list_inside_its_selector = assert_equal(
    [%w[ink-2 fill]],
    pairs(":root { #{PALETTE} } .a { color: var(--ink-2); } .b :is(h1, h2) { background: var(--fill); }")
  )

  def test_reads_a_nested_rule_s_declarations_as_its_own = assert_equal(
    [%w[ink-2 fill]],
    pairs(":root { #{PALETTE} } .a { & h2 { color: var(--ink-2); } background: var(--fill); }")
  )

  def test_gives_content_the_text_colors_and_grounds_its_ground_redefines = assert_equal(
    [%w[paper ink], %w[ink-2 ink]],
    inside(".b", ".a { color: var(--ink); } .b { color: var(--paper); background: var(--ink); --ink: var(--paper); --fill: transparent; } .c { background: var(--fill); } .d { color: var(--ink-2); }")
  )

  def test_paints_the_unredefined_text_colors_and_grounds_of_the_page_on_content = assert_equal(
    [%w[paper ink], %w[paper fill], %w[ink ink], %w[ink fill]],
    inside(".b", ".a { color: var(--ink); } .b { color: var(--paper); background: var(--ink); } .c { background: var(--fill); }")
  )

  def test_leaves_the_page_s_ground_out_of_content = assert_equal [%w[paper ink]], inside(".b", "body { background: var(--paper); } .b { color: var(--paper); background: var(--ink); }")

  def test_refuses_a_content_ground_without_a_text_color_and_a_ground = assert_raises(ArgumentError) { inside(".b", ".b { color: var(--paper); }") }

  def test_resolves_a_nested_selector_against_each_selector_around_it = assert_equal(
    [":is(.a, .b) > p", ":is(.a, .b) li"],
    TextColors::StyleSheet.new(".a, .b { & > p, li { color: red; } }").rules.flat_map(&:selectors)
  )

  def test_leaves_out_the_rules_of_forced_colors_mode = assert_empty pairs(":root { #{PALETTE} } @media (forced-colors: active) { .a { color: CanvasText; } .b { background: var(--fill); } }")

  def test_reads_the_rules_inside_another_at_rule = assert_equal [%w[ink fill]], pairs(":root { #{PALETTE} } @media (width < 760px) { .a { color: var(--ink); } .b { background: var(--fill); } }")

  def test_counts_no_ground_behind_generated_content_or_a_void_element = assert_empty pairs(":root { #{PALETTE} } .a { color: var(--ink); } .b::before { background: var(--ink); } .c input[type=\"checkbox\"]:checked { background: var(--ink); }")

  def test_refuses_a_color_it_can_t_measure
    error = assert_raises(ArgumentError) { pairs(":root { #{PALETTE} } .a code { background: color-mix(in srgb, var(--paper) 14%, transparent); }") }

    assert_includes error.message, ".a code: color-mix"
  end

  def test_measures_wcag_s_contrast_in_each_scheme
    palette = TextColors::Palette.of(TextColors::StyleSheet.new(":root { --ink: light-dark(#000000, #777777); --paper: #ffffff; }").rules)

    assert_equal [21.0, 4.48], %i[light dark].map { palette.contrast("ink", "paper", it).round(2) }
  end

  private def inside(selector, css)
    rules = TextColors::StyleSheet.new(":root { #{PALETTE} } #{css}").rules
    TextColors.inside(rules, TextColors::Palette.of(rules), selector)
  end

  private def pairs(css)
    rules = TextColors::StyleSheet.new(css).rules
    TextColors.pairs(rules, TextColors::Palette.of(rules)).sort
  end
end
