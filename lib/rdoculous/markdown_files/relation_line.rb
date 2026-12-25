# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: MIT-0
#++

module RDoculous
  module MarkdownFiles
    class RelationLine < Data.define(:relation, :links)
      def self.all(relations, links) = relations.reject(&:empty?).map { new(relation: it, links:).node }

      def node = Nodes.paragraph([Nodes.text("#{relation.label}: "), *names])

      private def names = Nodes.joined(relatives.map { RelativeName.new(relative: it, links:).nodes })

      private def relatives = relation.relatives
    end
  end
end
