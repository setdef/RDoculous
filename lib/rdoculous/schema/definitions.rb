# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later
#++

module RDoculous
  class Schema
    class Definitions
      # The one form of a KDL Query that a ref can have here.
      BY_ID = /\A\[id="(?<id>[^"]+)"\]\z/

      def self.within(node) = node.iter_children.flat_map { [it, *within(it)] }

      def self.query(node) = node.get("ref")&.as_string

      def initialize(document) = @nodes = Definitions.within(document).group_by { it.get("id")&.as_string }

      def rule(node) = Rule.new(target(node), self)

      private def target(node) = Definitions.query(node)&.then { defined_by(it) } || node

      private def defined_by(query) = @nodes.fetch(query[BY_ID, :id]).fetch(0)
    end
  end
end
