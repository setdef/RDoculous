# frozen_string_literal: true

module RDoculous
  class Schema
    class Node
      def self.all(document) = document.all("node").map { new(Rule.new(it)) }

      attr_reader :name

      def initialize(rule)
        @name = rule.title
        @count = Count.at_most(rule.number("max"))
        @value = Value.new(rule.part("value"))
      end

      def faults(settings) = [*extra(settings), *settings.flat_map { faults_of(it) }]

      private def extra(settings) = @count.beyond(settings).map { Fault.at(it, too_often(settings.size)) }

      private def too_often(count) = "#{name} is given #{count} times, and RDoculous takes at most #{@count.max}"

      private def faults_of(setting) = [*properties(setting), children(setting), *@value.faults(setting)].compact

      private def properties(setting) = setting.properties.map { Fault.at(it, "#{name} can't have a property") }

      private def children(setting) = setting.children? ? Fault.at(setting, "#{name} can't have child nodes") : nil
    end
  end
end
