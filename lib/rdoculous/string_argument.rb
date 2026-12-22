# frozen_string_literal: true

module RDoculous
  class StringArgument < Data.define(:call)
    def line = text.split.join(" ")

    private def text = strings.join.scrub

    private def strings = call.arguments.arguments.map(&:unescaped)
  end
end
