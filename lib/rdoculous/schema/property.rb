# frozen_string_literal: true

module RDoculous
  class Schema
    class Property
      def self.of(rule) = rule.flag("required") ? RequiredProperty.new(rule) : new(rule)

      attr_reader :key

      def initialize(rule)
        @key = rule.title
        @type = Type.new(name: rule.word("type"))
        @choices = Choices.of(rule.optional("enum"))
      end

      def missing(_setting) = []

      def faults(entry) = @type.faults(key, [entry]).then { it.empty? ? @choices.faults(key, entry) : it }
    end
  end
end
