# frozen_string_literal: true

module RDoculous
  class GitHubMarkdown
    class CodeBlock < Data.define(:node)
      RUBY = %w[ruby jruby macruby rake rb rbx].freeze

      def self.highlight(root) = all(root).each(&:highlight)

      def self.all(root) = blocks(root).map { new(node: it) }

      def self.blocks(root) = root.walk.select { it.type == :code_block }

      def highlight = (node.replace(highlighted) if ruby?)

      private def ruby? = RUBY.include?(language)

      private def language = words.first&.downcase

      private def words = node.fence_info.split

      private def highlighted = Commonmarker::Node.new(:html_block).tap { it.literal = html }

      private def html = %(<pre lang="#{language}"><code>#{RDoc::TokenStream.to_html(RDoc::Parser::RubyColorizer.colorize(node.literal))}</code></pre>\n)
    end
  end
end
