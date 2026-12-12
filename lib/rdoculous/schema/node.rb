# frozen_string_literal: true

module RDoculous
  class Schema
    class Node
      def self.all(parent) = parent.parts("node").map { new(it) }

      attr_reader :name

      def initialize(rule)
        @name = rule.title
        @limit = Limit.of(rule)
        @shape = Shape.new(rule, name:)
      end

      def faults(settings) = [*extra(settings), *settings.flat_map { @shape.faults(it) }]

      private def extra(settings) = @limit.beyond(settings).map { |setting, most| Fault.at(setting, too_often(settings.size, most)) }

      private def too_often(count, most) = "#{name} is given #{count} times, and RDoculous takes at most #{most}"
    end
  end
end
