# frozen_string_literal: true

module RDoculous
  class Schema
    class Count < Data.define(:min, :max)
      def self.of(rule) = new(min: rule.number("min"), max: rule.number("max"))

      def self.at_most(max) = new(min: 0, max:)

      def short?(items) = items.size < min

      def beyond(items) = items.drop(max).first(1)
    end
  end
end
