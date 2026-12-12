# frozen_string_literal: true

module RDoculous
  class TitleTrim < Data.define(:phrases)
    SECTION = "Examples"

    def self.of(titles) = new(phrases: forms(titles).map { Words.of(it) })

    # Trims nothing: a project's settings can turn trimming off.
    module NONE
      def self.of(_titles) = TitleTrim.new(phrases: [])
    end

    def self.forms(titles) = [*titles, SECTION].flat_map { Inflection.forms(it) }

    def list(examples) = examples.map { listing(it) }.sort_by(&:order)

    def listing(example) = ListedExample.new(example:, title: trim(example.title))

    def trim(title) = cut(Words.of(title)).then { it.empty? ? title : it.to_s }

    private def cut(words) = cut_once(words).then { (it == words) ? words : cut(it) }

    private def cut_once(words) = phrases.reduce(words) { |rest, phrase| rest.without(phrase) }
  end
end
