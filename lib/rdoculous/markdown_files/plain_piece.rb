# frozen_string_literal: true

module RDoculous
  module MarkdownFiles
    class PlainPiece < Data.define(:node)
      def show(html) = (node.delete if html.hides? && whole?)

      # A piece that holds raw HTML may hold the end of what hides it.
      private def whole? = node.walk.none? { Piece.kind(it) == RawPiece }
    end
  end
end
