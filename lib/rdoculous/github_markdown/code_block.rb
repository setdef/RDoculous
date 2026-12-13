# frozen_string_literal: true

module RDoculous
  class GitHubMarkdown
    class CodeBlock < Data.define(:node)
      RUBY = %w[ruby jruby macruby rake rb rbx].freeze

      DRAWN = %w[mermaid].freeze

      def self.highlight(root) = all(root).each(&:highlight)

      def self.all(root) = blocks(root).map { new(node: it) }

      def self.blocks(root) = root.walk.select { it.type == :code_block }

      def highlight = (node.replace(highlighted) if language && !drawn?)

      private def drawn? = DRAWN.include?(language)

      private def ruby? = RUBY.include?(language)

      private def language = node.fence_info.split.first&.downcase

      private def highlighted = Commonmarker::Node.new(:html_block).tap { it.literal = html }

      private def html = (ruby? ? ruby : scopes).to_s

      private def ruby = RubyColors.new(text: node.literal, language:)

      private def scopes = Scopes.new(node:)
    end
  end
end
