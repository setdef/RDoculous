# frozen_string_literal: true

module RDoculous
  module MarkdownFiles
    class LlmsTxt < Data.define(:title, :summary, :lists)
      PATH = "llms.txt"

      def text = Manuscript.new(blocks: Outline.titled(title, [*quotation, *sections])).text

      private def quotation = [summary].compact.map { Nodes.quotation(it) }

      private def sections = lists.flat_map(&:blocks)
    end
  end
end
