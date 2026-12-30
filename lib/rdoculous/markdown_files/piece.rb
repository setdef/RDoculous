# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: MIT-0
#++

module RDoculous
  module MarkdownFiles
    module Piece
      KINDS = { frontmatter: FrontPiece, html_block: RawPiece, html_inline: RawPiece, link: LinkPiece }.freeze

      def self.all(root) = root.walk.map { of(it) }

      def self.of(node) = kind(node).new(node:)

      def self.kind(node) = KINDS.fetch(node.type, PlainPiece)
    end
  end
end
