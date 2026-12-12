# frozen_string_literal: true

module RDoculous
  class Words < Data.define(:list)
    def self.of(text) = new(list: text.split)

    def without(phrase) = without_start(phrase).without_end(phrase)

    def same?(words) = words.map(&:downcase) == list.map(&:downcase)

    def size = list.size

    def empty? = list.empty?

    def to_s = list.join(" ")

    def without_start(phrase) = phrase.starts?(list) ? Words.new(list: list.drop(phrase.size)) : self

    def without_end(phrase) = phrase.ends?(list) ? first(size - phrase.size) : self

    def first(count) = Words.new(list: list.first(count))

    def starts?(words) = same?(words.first(size))

    def ends?(words) = same?(words.last(size))
  end
end
