# frozen_string_literal: true

module RDoculous
  module MarkdownFiles
    class TextPage < Data.define(:path, :file, :pages)
      def blocks = document.is_a?(GitHubMarkdown::Document) ? guide.blocks : prose.blocks([document])

      private def document = file.parse(file.comment)

      private def guide = Guide.new(document:, rendering:, counterpart: Counterpart.new(page: path, pages:))

      private def rendering = GitHubMarkdown::Rendering.new(document:, path:, file:)

      private def prose = Prose.of(path, file, pages)
    end
  end
end
