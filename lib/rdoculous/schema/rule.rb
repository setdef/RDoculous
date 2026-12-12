# frozen_string_literal: true

module RDoculous
  class Schema
    class Rule
      def initialize(node)
        @node = node
        @parts = node.iter_children.group_by { it.name.value }
      end

      def title = @node[0].as_string.to_s

      def all(name) = @parts.fetch(name, [])

      def part(name) = Rule.new(only(name))

      def number(name) = only(name)[0].as_integer.to_i

      def word(name) = only(name)[0].as_string.to_s

      private def only(name) = all(name).fetch(0)
    end
  end
end
