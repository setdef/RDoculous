# frozen_string_literal: true

module RDoculous
  module MarkdownFiles
    class Sight < Data.define(:html)
      def of(root)
        Piece.all(root).each { it.show(html) }
        root.to_a
      end
    end
  end
end
