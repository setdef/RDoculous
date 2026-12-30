# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: MIT-0
#++

module RDoculous
  module MarkdownFiles
    class LinkPiece < Data.define(:node)
      def show(html) = html.links?(node.url) ? PlainPiece.new(node:).show(html) : unwrap

      # Each node of the text is a piece too, which hides itself.
      private def unwrap = lift_text.then { node.delete }

      private def lift_text = node.to_a.each { node.insert_before(it) }
    end
  end
end
