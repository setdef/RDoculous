# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later
#++

module RDoculous
  class Schema
    class Rule
      def self.of(document) = Definitions.new(document).rule(document)

      def initialize(node, definitions)
        @node = node
        @definitions = definitions
        @parts = node.iter_children.group_by { it.name.value }
      end

      def title = @node[0].as_string.to_s

      def words = @node.entries.map { it.value.as_string.to_s }

      def integer = @node[0].as_integer.to_i

      def parts(name) = @parts.fetch(name, []).map { @definitions.rule(it) }

      def part(name) = parts(name).fetch(0)

      def optional(name) = parts(name).first

      def number(name) = part(name).integer

      def word(name) = part(name).title

      def flag(name) = optional(name)&.boolean || false

      def boolean = @node[0].as_bool == true
    end
  end
end
