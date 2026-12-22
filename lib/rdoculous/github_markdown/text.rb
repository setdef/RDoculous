# frozen_string_literal: true

module RDoculous
  class GitHubMarkdown
    module Text
      PIECES = { text: :literal, code: :literal, math: :literal, shortcode: :emoji, softbreak: :space, linebreak: :space }.freeze

      def self.of(node) = node.walk.sum("") { piece(it) }

      def self.piece(node) = public_send(PIECES.fetch(node.type, :nothing), node)

      def self.literal(node) = node.literal

      def self.emoji(node) = CONVERTER.to_html(node)

      def self.space(_node) = " "

      def self.nothing(_node) = ""
    end
  end
end
