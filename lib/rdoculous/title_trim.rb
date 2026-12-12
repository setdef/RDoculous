# frozen_string_literal: true

module RDoculous
  class TitleTrim < Data.define(:phrases)
    SECTION = "Examples"

    def self.of(titles) = new(phrases: forms(titles).map { Words.of(it) })

    def self.forms(titles) = [*titles, SECTION].flat_map { Inflection.forms(it) }

    def trim(title) = cut(Words.of(title)).then { it.empty? ? title : it.to_s }

    private def cut(words) = cut_once(words).then { (it == words) ? words : cut(it) }

    private def cut_once(words) = phrases.reduce(words) { |rest, phrase| rest.without(phrase) }
  end
end
