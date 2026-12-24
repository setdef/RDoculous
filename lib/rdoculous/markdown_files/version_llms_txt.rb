# frozen_string_literal: true

module RDoculous
  module MarkdownFiles
    class VersionLlmsTxt < Data.define(:edition, :look)
      def path = LlmsTxt::PATH

      def text = LlmsTxt.new(title: edition.title, summary: look.summary, lists:).text

      private def lists = edition.lists + VersionLists.beside(look)
    end
  end
end
