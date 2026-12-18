# frozen_string_literal: true

module RDoculous
  class ReadComment < Data.define(:text, :markup)
    def self.of(text, directives) = new(text:, markup: directives["markup"]&.first&.downcase)

    def text? = text.match?(/\S/)

    NONE = new(text: "", markup: nil)
  end
end
