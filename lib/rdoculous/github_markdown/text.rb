# frozen_string_literal: true

module RDoculous
  class GitHubMarkdown
    module Text
      LITERAL = %i[text code].freeze

      BREAK = %i[softbreak linebreak].freeze

      def self.of(node) = node.walk.sum("") { piece(it) }

      def self.piece(node)
        type = node.type
        return node.literal if LITERAL.include?(type)

        BREAK.include?(type) ? " " : ""
      end
    end
  end
end
