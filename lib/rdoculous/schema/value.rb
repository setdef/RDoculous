# frozen_string_literal: true

module RDoculous
  class Schema
    class Value
      def self.of(rule, name:) = rule ? new(rule) : Valueless.new(name)

      def initialize(rule)
        @count = Count.of(rule)
        @type = Type.new(name: rule.word("type"))
      end

      def faults(setting) = [*@count.faults(setting), *@type.faults(setting.name, setting.arguments)]
    end
  end
end
