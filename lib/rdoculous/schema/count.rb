# frozen_string_literal: true

module RDoculous
  class Schema
    class Count < Data.define(:min, :limit)
      def self.of(rule) = new(min: rule.number("min"), limit: Limit.of(rule))

      def faults(setting) = [*setting.short_of(min), *setting.past(limit)]
    end
  end
end
