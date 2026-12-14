# frozen_string_literal: true

module RDoculous
  class Schema
    class Validation < Data.define(:type, :choices)
      def self.of(rule) = new(type: Type.new(name: rule.word("type")), choices: Choices.of(rule.optional("enum")))

      def faults(owner, entry) = type.faults(owner, entry).then { it.empty? ? choices.faults(owner, entry) : it }
    end
  end
end
