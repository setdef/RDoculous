# frozen_string_literal: true

module RDoculous
  class Schema
    class Value
      def self.of(rule, name:) = rule ? new(rule, name:) : Valueless.new(name)

      def initialize(rule, name:)
        @count = Count.of(rule, name:)
        @validation = Validation.of(rule)
      end

      def faults(setting) = [*@count.faults(setting), *setting.arguments.flat_map { @validation.faults(setting.name, it) }]
    end
  end
end
