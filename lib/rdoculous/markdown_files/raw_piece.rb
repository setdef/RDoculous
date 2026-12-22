# frozen_string_literal: true

module RDoculous
  module MarkdownFiles
    class RawPiece < Data.define(:node)
      def show(html) = keep(html.read(node.literal))

      private def keep(text) = text.strip.empty? ? node.delete : node.literal = text
    end
  end
end
