# frozen_string_literal: true

module RDoculous
  module MarkdownFiles
    class SignatureLine < Data.define(:member)
      def node = Nodes.paragraph([*notations, *Remark.new(member:).nodes, *types])

      private def notations = Nodes.joined(member.notations.map { [Nodes.code(it)] })

      private def types = overloads.empty? ? [] : [Nodes.text(": "), Nodes.code(overloads)]

      private def overloads
        # The bar is RBS's syntax between the overloads of a method.
        member.types.join(" | ")
      end
    end
  end
end
