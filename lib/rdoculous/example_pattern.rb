# frozen_string_literal: true

module RDoculous
  class ExamplePattern < Data.define(:text)
    def self.of(setting) = new(text: setting.string)

    def match?(path) = Glob.match?(text, path)

    def holds?(example) = match?(example.path)

    def name = text[PathPattern::FIXED] || text
  end
end
