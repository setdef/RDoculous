# frozen_string_literal: true

module RDoculous
  class Schema
    class Choices < Data.define(:values)
      def self.of(rule) = rule ? new(values: rule.words) : AnyChoice

      def faults(key, entry) = allows?(entry) ? [] : [Fault.at(entry, "#{key} takes #{values.join(' or ')}, not #{Type.written(entry)}")]

      private def allows?(entry) = values.include?(entry.value.as_string.to_s)
    end
  end
end
