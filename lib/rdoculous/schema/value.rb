# frozen_string_literal: true

module RDoculous
  class Schema
    class Value
      def self.arguments(number) = "#{number} argument#{'s' unless number == 1}"

      def initialize(rule)
        @count = Count.of(rule)
        @type = Type.new(name: rule.word("type"))
      end

      def faults(setting) = [too_few(setting), *too_many(setting), *@type.faults(setting)].compact

      private def too_few(setting) = @count.short?(setting.arguments) ? Fault.at(setting, fewest(setting)) : nil

      private def too_many(setting) = @count.beyond(setting.arguments).map { Fault.at(it, most(setting)) }

      private def fewest(setting) = "#{setting.name} takes at least #{Value.arguments(@count.min)}"

      private def most(setting) = "#{setting.name} takes at most #{Value.arguments(@count.max)}"
    end
  end
end
