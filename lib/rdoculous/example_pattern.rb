# frozen_string_literal: true

module RDoculous
  class ExamplePattern < Data.define(:text)
    FIXED = /[^*?\[{\\]*/

    def self.of(setting) = new(text: setting.string)

    def match?(path) = Glob.match?(text, path)

    def name = fixed.empty? ? text : fixed

    private def fixed = text[FIXED].to_s
  end
end
