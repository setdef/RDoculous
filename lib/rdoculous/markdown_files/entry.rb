# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: MIT-0
#++

module RDoculous
  module MarkdownFiles
    class Entry < Data.define(:member, :links)
      MISSING = "Not documented."

      def blocks = Notation.new(member:).then { Outline.headed(it.name, [*it.codes, *details, *source]) }

      private def details = text + relations

      private def source = member.excerpts.flat_map { links.source(it) }

      private def text = member.described? ? commentary.blocks : []

      private def commentary = Commentary.new(object: member.code_object, links:, missing: [Nodes.sentence(MISSING)])

      private def relations = RelationLine.all(member.relations, links)
    end
  end
end
