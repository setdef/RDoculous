# frozen_string_literal: true

module RDoculous
  module MarkdownFiles
    class FrontPiece < Data.define(:node)
      def show(_html) = yaml.empty? ? node.delete : node.replace(block)

      private def block = Nodes.fence("yaml", yaml)

      private def yaml = GitHubMarkdown::FrontMatter::Text.new(literal: node.literal).yaml.to_s
    end
  end
end
