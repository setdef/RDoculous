# frozen_string_literal: true

module RDoculous
  module MarkdownFiles
    class TextPage < Data.define(:file, :counterpart)
      def path = counterpart.page

      def blocks = document.is_a?(GitHubMarkdown::Document) ? guide.blocks : prose.blocks([document])

      private def document = file.parse(file.comment)

      private def guide = Guide.new(document:, rendering:, counterpart:)

      private def rendering = GitHubMarkdown::Rendering.new(document:, path:, file:)

      private def prose = Prose.of(file, counterpart)
    end
  end
end
