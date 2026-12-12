# frozen_string_literal: true

module RDoculous
  class TitleTrim < Data.define(:repeated)
    SECTION = "Examples"

    def self.of(titles) = new(repeated: Regexp.union(forms(titles).map { phrase(it) }))

    module NONE
      def self.of(_titles) = TitleTrim.new(repeated: Regexp.union)
    end

    def self.forms(titles) = [*titles, SECTION].flat_map { Inflection.forms(it) }

    def self.phrase(text) = Regexp.new(text.split.map { Regexp.escape(it) }.join('\s+'), Regexp::IGNORECASE)

    def list(examples) = examples.map { listing(it) }.sort_by(&:order)

    def listing(example) = ListedExample.new(example:, title: trim(example.title))

    def trim(title) = title.gsub(ends, "").then { it.empty? ? title : it }

    private def ends = /\A(?:#{repeated}(?:\s+|\z))+|(?:\s+#{repeated})+\z/
  end
end
