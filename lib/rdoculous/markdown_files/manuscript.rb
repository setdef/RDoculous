# frozen_string_literal: true

module RDoculous
  module MarkdownFiles
    class Manuscript < Data.define(:blocks)
      # Code is always between fences, as code in a list or without a language
      # would otherwise be marked by its indentation alone.
      OPTIONS = GitHubMarkdown::OPTIONS.merge(render: GitHubMarkdown::OPTIONS.fetch(:render).merge(prefer_fenced: true)).freeze

      def text = Nodes.holding(:document, blocks).to_commonmark(options: OPTIONS)
    end
  end
end
