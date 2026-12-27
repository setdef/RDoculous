# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

require "strscan"

# The pairs of text color and ground that a browser could paint from a theme's
# style sheet, and the contrast of each. A browser paints text on the ground of
# the nearest element around it that has one, which depends on the page's
# markup. Without the markup, a text color that a rule declares without a ground
# counts on the page's ground and on every ground that a rule declares without a
# text color.
module TextColors
  NONE = %w[inherit currentColor transparent none initial unset].freeze

  # In forced colors mode, a browser paints the reader's colors in place of the
  # theme's.
  FORCED = /forced-colors:\s*active/

  # In the order of light-dark()'s colors.
  SCHEMES = %i[light dark].freeze

  module Selector
    def self.list(text) = split(text, /,/)

    def self.subject(selector) = split(selector, /[\s>+~]/).last.to_s

    # Without an &, the elements that a nested rule styles are inside those of
    # the rule around it.
    def self.nest(selector, parents)
      return selector unless parents

      parent = parents.one? ? parents.first : ":is(#{parents.join(', ')})"
      selector.include?("&") ? selector.gsub("&", parent) : "#{parent} #{selector}"
    end

    def self.split(text, separator)
      depth = 0
      text.scan(/"[^"]*"|'[^']*'|./m).slice_when do |before, after|
        depth += { "(" => 1, ")" => -1 }.fetch(before, 0)
        depth.zero? && (separator.match?(before) || separator.match?(after))
      end.map { it.join.strip }.reject { it.empty? || /\A#{separator}\z/.match?(it) }
    end
  end

  Rule = Data.define(:selectors, :declarations) do
    # A box that ::before or ::after generates can't hold text, and nor can a
    # void element, such as <input>.
    def holds_text? = !selectors.all? { Selector.subject(it).match?(/::(?:before|after)\z|\A(?:input|img|hr)\b/) }

    def page? = selectors.any? { Selector.subject(it).match?(/\A(?:body|html|:root)\b/) }

    def color(palette) = palette.color_of(declarations["color"], self)

    def ground(palette) = (palette.color_of(declarations["background"] || declarations["background-color"], self) if holds_text?)

    # The palette's colors that the rule redefines inside its element, each with
    # the color that stands for it there, or nil for none.
    def redefinitions(palette) = declarations.filter_map { |property, value| [property.delete_prefix("--"), value[/\Avar\(--([\w-]+)\)\z/, 1]] if palette.color?(property.delete_prefix("--")) }.to_h
  end

  # crass 1.0.10, a gem that parses CSS, reads a nested rule as a broken
  # declaration.
  class StyleSheet
    TEXT = /(?:[^{};"']|"[^"]*"|'[^']*')*/

    attr_reader :rules

    def self.read(path) = new(File.read(path))

    def initialize(css)
      @scanner = StringScanner.new(css.gsub(%r{/\*.*?\*/}m, ""))
      @rules = []
      block(nil)
    end

    private def block(selectors)
      declarations = {}
      loop do
        text = @scanner.scan(TEXT).strip
        mark = @scanner.getch
        next nested(text, selectors) if mark == "{"

        declare(declarations, text)
        break unless mark == ";"
      end
      @rules << Rule.new(selectors:, declarations:) if selectors && !declarations.empty?
    end

    private def nested(prelude, selectors)
      return block(Selector.list(prelude).map { Selector.nest(it, selectors) }) unless prelude.start_with?("@")

      kept = @rules
      @rules = [] if FORCED.match?(prelude)
      block((selectors unless prelude.start_with?("@font-face")))
      @rules = kept
    end

    private def declare(declarations, text)
      property, value = text.split(":", 2)
      declarations[property.strip] = value.strip.delete_suffix("!important").strip if value
    end
  end

  class Palette
    COLOR = /\A(?:light-dark\((#\h{6}),\s*(#\h{6})\)|(#\h{6}))\z/

    def self.of(rules) = new(rules.select { it.selectors == [":root"] }.flat_map { it.declarations.to_a }.filter_map { color(*it) }.to_h)

    def self.color(property, value)
      hexes = value.match(COLOR)&.captures&.compact
      [property.delete_prefix("--"), SCHEMES.zip(hexes * 2).to_h] if hexes
    end

    def initialize(colors) = @colors = colors

    def color?(name) = @colors.key?(name)

    # The contrast of any other color, such as a mix with transparent, depends
    # on the ground behind it.
    def color_of(value, rule)
      return if value.nil? || NONE.include?(value)

      name = value[/\Avar\(--([\w-]+)\)\z/, 1]
      return name if @colors.key?(name)

      raise ArgumentError, "#{rule.selectors.join(', ')}: #{value} isn't a color of the palette, so no test can measure it"
    end

    # WCAG 2.2's contrast ratio.
    def contrast(text, ground, scheme)
      lighter, darker = [text, ground].map { luminance(@colors.fetch(it).fetch(scheme)) }.sort.reverse
      (lighter + 0.05) / (darker + 0.05)
    end

    # WCAG 2.2's relative luminance.
    private def luminance(hex)
      red, green, blue = hex.delete_prefix("#").scan(/../).map do
        channel = it.to_i(16) / 255.0
        (channel <= 0.04045) ? channel / 12.92 : ((channel + 0.055) / 1.055) ** 2.4
      end
      (0.2126 * red) + (0.7152 * green) + (0.0722 * blue)
    end
  end

  def self.pairs(rules, palette)
    given = rules.map { [it.color(palette), it.ground(palette), it.page?] }
    texts = given.filter_map { |color, ground, _| color unless ground }
    grounds = given.filter_map { |color, ground, page| ground if page || !color }
    (given.map { it.first(2) }.select(&:all?) + texts.product(grounds)).uniq
  end

  # Like .pairs, for the content of the element that the rule for +selector+
  # styles. A color of the palette that the rule redefines takes its new meaning
  # there, and a ground redefined as no color leaves the element's ground
  # showing.
  def self.inside(rules, palette, selector)
    owner = rules.find { it.selectors.include?(selector) && it.color(palette) && it.ground(palette) }
    raise ArgumentError, "#{selector} isn't a rule with a text color and a ground" unless owner

    meaning = owner.redefinitions(palette)
    others = (rules - [owner]).map { |rule| [rule.color(palette), rule.ground(palette), rule.page?] }
    texts = others.filter_map { |color, ground, _| meaning.fetch(color, color) unless ground }
    grounds = others.filter_map { |color, ground, page| meaning.fetch(ground, ground) unless color || page }
    ([owner.color(palette)] + texts).compact.product([owner.ground(palette)] + grounds.compact).uniq
  end
end
