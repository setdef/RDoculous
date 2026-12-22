# frozen_string_literal: true

module RDoculous
  module MarkdownFiles
    class Entry < Data.define(:member, :links)
      MISSING = "Not documented."

      def blocks = Notation.new(member:).then { Outline.headed(it.name, [*it.codes, *details]) }

      private def details = text + relations

      private def text = member.described? ? commentary.blocks : []

      private def commentary = Commentary.new(object: member.code_object, links:, missing: [Nodes.sentence(MISSING)])

      private def relations = RelationLine.all(member.relations, links)
    end
  end
end
