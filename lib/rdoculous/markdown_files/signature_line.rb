# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: MIT-0
#++

module RDoculous
  module MarkdownFiles
    class SignatureLine < Data.define(:member)
      def node = Nodes.paragraph([*notations, *Remark.new(member:).nodes, *types])

      private def notations = Nodes.joined(member.notations.map { [Nodes.code(it)] })

      private def types = [overloads].reject(&:empty?).flat_map { [Nodes.text(": "), Nodes.code(it)] }

      private def overloads
        # The bar is RBS's syntax between the overloads of a method.
        member.types.join(" | ")
      end
    end
  end
end
