# frozen_string_literal: true

module RDoculous
  module MarkdownFiles
    module Piece
      KINDS = { frontmatter: FrontPiece, html_block: RawPiece, html_inline: RawPiece }.freeze

      def self.all(root) = root.walk.map { of(it) }

      def self.of(node) = kind(node).new(node:)

      def self.kind(node) = KINDS.fetch(node.type, PlainPiece)
    end
  end
end
