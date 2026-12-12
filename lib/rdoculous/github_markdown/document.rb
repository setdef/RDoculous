# frozen_string_literal: true

module RDoculous
  class GitHubMarkdown
    class Document < RDoc::Markup::Document
      attr_reader :root, :markdown

      def initialize(root, markdown)
        super()
        @root = root
        @markdown = markdown
        @nodes = root.walk.group_by(&:type)
      end

      def headings = nodes(:heading).map { Heading.of(it) }

      def title = headings.first&.html

      def snippet = Snippet.of(nodes(:paragraph).first)

      def html = markdown.html(root)

      private def nodes(type) = @nodes.fetch(type, [])
    end
  end
end
