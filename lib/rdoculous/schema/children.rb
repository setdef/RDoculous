# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later
#++

module RDoculous
  class Schema
    class Children
      def self.of(rule, owner:) = rule ? new(rule, owner:) : Childless.new(owner)

      def initialize(rule, owner:)
        @nodes = Node.all(rule).to_h { [it.name, it] }
        @owner = owner
      end

      def faults(settings) = settings.flat_map { |name, named| rule(name).faults(named) }

      def faults_in(setting) = faults(setting.children)

      private def rule(name) = @nodes.fetch(name) { Unnamed.new(name:, owner: @owner) }
    end
  end
end
