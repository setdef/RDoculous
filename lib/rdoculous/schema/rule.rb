# frozen_string_literal: true

module RDoculous
  class Schema
    class Rule
      def initialize(node)
        @node = node
        @parts = node.iter_children.group_by { it.name.value }
      end

      def title = @node[0].as_string.to_s

      def words = @node.entries.map { it.value.as_string.to_s }

      def integer = @node[0].as_integer.to_i

      def parts(name) = @parts.fetch(name, []).map { Rule.new(it) }

      def part(name) = parts(name).fetch(0)

      def optional(name) = parts(name).first

      def number(name) = part(name).integer

      def word(name) = part(name).title

      def flag(name) = optional(name)&.boolean || false

      def boolean = @node[0].as_bool == true
    end
  end
end
