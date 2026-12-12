# frozen_string_literal: true

module RDoculous
  class Schema
    class Value
      def self.arguments(number) = "#{number} argument#{'s' unless number == 1}"

      def self.of(rule, name:) = rule ? new(rule) : Valueless.new(name)

      def initialize(rule)
        @count = Count.of(rule)
        @type = Type.new(name: rule.word("type"))
      end

      def faults(setting) = [*too_few(setting), *too_many(setting), *@type.faults(setting.name, setting.arguments)]

      private def too_few(setting) = [Fault.at(setting, fewest(setting))].select { @count.short?(setting.arguments) }

      private def too_many(setting) = @count.beyond(setting.arguments).map { Fault.at(it, most(setting)) }

      private def fewest(setting) = "#{setting.name} takes at least #{Value.arguments(@count.min)}"

      private def most(setting) = "#{setting.name} takes at most #{Value.arguments(@count.max)}"
    end
  end
end
