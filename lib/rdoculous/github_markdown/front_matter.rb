# frozen_string_literal: true

module RDoculous
  class GitHubMarkdown
    class FrontMatter < Data.define(:node)
      DELIMITER = "---"

      def self.rewrite(root) = all(root).each(&:show)

      def self.quote(root) = all(root).each(&:quote)

      def self.all(root) = root.walk.select { it.type == :frontmatter }.map { new(node: it) }

      def show = node.replace(shown)

      def quote = yaml.empty? ? node.delete : node.replace(quotation)

      private def shown = Commonmarker::Node.new(:html_block).tap { it.literal = html }

      private def html = text.html

      private def quotation = MarkdownFiles::Nodes.fence("yaml", yaml)

      private def yaml = text.yaml.to_s

      private def text = Text.new(literal: node.literal)
    end
  end
end
