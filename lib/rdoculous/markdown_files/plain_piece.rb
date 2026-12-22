# frozen_string_literal: true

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
