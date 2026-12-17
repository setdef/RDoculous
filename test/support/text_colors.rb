# frozen_string_literal: true

require "strscan"

# What a theme's style sheet says about the colors of its text, read without
# a browser: which text color a browser can paint on which ground, and the
# contrast between the two in each scheme.
#
# A browser paints a text color on the ground of the nearest element around
# it that has one. Which element is around which is in the page's markup,
# which a style sheet doesn't show, so a test that reads only the style
# sheet counts every pair a browser could paint: each rule's text color on
# its own ground, and each text color that a rule declares without a ground
# on the page's ground and on every ground that a rule declares without a
# text color.
module TextColors
  # The values of color and background that are none of the theme's colors.
  NONE = %w[inherit currentColor transparent none initial unset].freeze

  # In forced colors mode, a browser paints the reader's colors in place of
  # the theme's.
  FORCED = /forced-colors:\s*active/

  # A browser paints light-dark()'s first color in the light scheme, and its
  # second in the dark.
  SCHEMES = %i[light dark].freeze

  # The parts of a selector, split at the commas or combinators outside
  # parentheses and strings.
  module Selector
    def self.list(text) = split(text, /,/)

    # The compound of a selector that matches the element it styles.
    def self.subject(selector) = split(selector, /[\s>+~]/).last.to_s

    # A nested rule's selector, written whole: & stands for the selectors of
    # the rule around it, and without &, that rule's elements are ancestors.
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
      end.map { it.join.strip }.reject { it.empty? || separator.match?(it) }
    end
  end

  # A rule of a style sheet: the selectors it styles, with nesting resolved,
  # and its declarations.
  Rule = Data.define(:selectors, :declarations) do
    # A box that ::before or ::after generates, and a void element such as
    # <input>, can't hold text, so the ground of a rule that styles only
    # those holds none.
    def holds_text? = !selectors.all? { Selector.subject(it).match?(/::(?:before|after)\z|\A(?:input|img|hr)\b/) }

    # The page's ground is behind every text color, whichever rule declares it.
    def page? = selectors.any? { Selector.subject(it).match?(/\A(?:body|html|:root)\b/) }

    def color(palette) = palette.color_of(declarations["color"], self)

    def ground(palette) = (palette.color_of(declarations["background"] || declarations["background-color"], self) if holds_text?)

    # The palette's colors that the rule gives another meaning inside the
    # element it styles, by declaring a custom property of the same name:
    # each is the name of the palette's color that now stands for it, or nil
    # for no color at all.
    def redefinitions(palette) = declarations.filter_map { |property, value| [property.delete_prefix("--"), value[/\Avar\(--([\w-]+)\)\z/, 1]] if palette.color?(property.delete_prefix("--")) }.to_h
  end

  # The rules of a style sheet, read from its text. crass 1.0.10, the Ruby
  # parser of CSS syntax, reads a nested rule as a broken declaration.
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

  # The colors that a style sheet's :root declares, each with its color in each
  # scheme.
  class Palette
    COLOR = /\A(?:light-dark\((#\h{6}),\s*(#\h{6})\)|(#\h{6}))\z/

    def self.of(rules) = new(rules.select { it.selectors == [":root"] }.flat_map { it.declarations.to_a }.filter_map { color(*it) }.to_h)

    def self.color(property, value)
      hexes = value.match(COLOR)&.captures&.compact
      [property.delete_prefix("--"), SCHEMES.zip(hexes * 2).to_h] if hexes
    end

    def initialize(colors) = @colors = colors

    def color?(name) = @colors.key?(name)

    # The name of the palette's color in a value, or nil for a value without
    # one. A test can't measure any other color, such as a mix, without the
    # ground behind it.
    def color_of(value, rule)
      return if value.nil? || NONE.include?(value)

      name = value[/\Avar\(--([\w-]+)\)\z/, 1]
      return name if @colors.key?(name)

      raise ArgumentError, "#{rule.selectors.join(', ')}: #{value} isn't a color of the palette, so no test can measure it"
    end

    # WCAG 2.2's contrast ratio between two of the palette's colors in a
    # scheme.
    def contrast(text, ground, scheme)
      lighter, darker = [text, ground].map { luminance(@colors.fetch(it).fetch(scheme)) }.sort.reverse
      (lighter + 0.05) / (darker + 0.05)
    end

    # WCAG 2.2's relative luminance of an sRGB color.
    private def luminance(hex)
      red, green, blue = hex.delete_prefix("#").scan(/../).map do
        channel = it.to_i(16) / 255.0
        (channel <= 0.04045) ? channel / 12.92 : ((channel + 0.055) / 1.055) ** 2.4
      end
      (0.2126 * red) + (0.7152 * green) + (0.0722 * blue)
    end
  end

  # Each pair of text color and ground that a browser could paint from the
  # rules.
  def self.pairs(rules, palette)
    given = rules.map { [it.color(palette), it.ground(palette), it.page?] }
    texts = given.filter_map { |color, ground, _| color unless ground }
    grounds = given.filter_map { |color, ground, page| ground if page || !color }
    (given.map { it.first(2) }.select(&:all?) + texts.product(grounds)).uniq
  end

  # Each pair of text color and ground that a browser could paint inside the
  # element that the rule for +selector+ styles, which holds a page's content
  # on a ground and a text color of its own. The page's rules for text and
  # grounds reach that content too, so each takes the meaning that the rule
  # gives it by redefining a color of the palette, and a ground redefined as
  # nothing leaves the element's ground showing.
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
