# frozen_string_literal: true

module RDoculous
  module MarkdownFiles
    class FrontLlmsTxt < Data.define(:look)
      def path = LlmsTxt::PATH

      def text = LlmsTxt.new(title: look.name, summary: look.summary, lists:).text

      private def lists = VersionLists.beside(look)
    end
  end
end
