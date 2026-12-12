# frozen_string_literal: true

module RDoculous
  class Schema
    class Limit < Data.define(:max)
      def self.of(rule) = new(max: rule.optional("max")&.integer)

      def beyond(items) = max&.then { |most| items.drop(most).first(1).product([most]) }.to_a
    end
  end
end
