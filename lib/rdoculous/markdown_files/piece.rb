# frozen_string_literal: true

module RDoculous
  module MarkdownFiles
    module Piece
      RAW = %i[html_block html_inline].freeze

      def self.raw?(node) = RAW.include?(node.type)

      def self.all(root) = root.walk.map { of(it) }

      def self.of(node) = (raw?(node) ? RawPiece : PlainPiece).new(node:)
    end
  end
end
