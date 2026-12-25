# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later
#++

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

      def faults(settings) = [*@limit.faults(settings) { too_often(settings.size, it) }, *settings.flat_map { @shape.faults(it) }]

      private def too_often(count, most) = "#{name} is given #{count} times, and RDoculous takes at most #{most}"
    end
  end
end
