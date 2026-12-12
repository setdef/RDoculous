# frozen_string_literal: true

module RDoculous
  class Schema
    class Limit < Data.define(:max)
      def self.of(rule) = new(max: rule.optional("max")&.integer)

      def beyond(items) = max ? items.drop(max).first(1) : []
    end
  end
end
