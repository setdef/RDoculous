# frozen_string_literal: true

module RDoculous
  class Schema
    class Property
      def self.of(rule) = rule.flag("required") ? RequiredProperty.new(rule) : new(rule)

      attr_reader :key

      def initialize(rule)
        @key = rule.title
        @validation = Validation.of(rule)
      end

      def missing(_setting) = []

      def faults(entry) = @validation.faults(key, entry)
    end
  end
end
