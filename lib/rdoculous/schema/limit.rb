# frozen_string_literal: true

module RDoculous
  class Schema
    class Limit < Data.define(:max)
      def self.of(rule) = new(max: rule.optional("max")&.integer)

      def faults(items)
        return [] unless (most = max) && (past = items[most])

        [Fault.at(past, yield(most))]
      end
    end
  end
end
