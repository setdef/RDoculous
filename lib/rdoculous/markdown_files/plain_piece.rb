# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: MIT-0
#++

module RDoculous
  module MarkdownFiles
    class PlainPiece < Data.define(:node)
      def show(html) = (node.delete if html.hides? && whole?)

      private def whole?
        # Raw HTML in a piece can end the element that hides it.
        node.walk.none? { Piece.kind(it) == RawPiece }
      end
    end
  end
end
