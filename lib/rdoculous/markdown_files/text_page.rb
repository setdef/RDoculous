# frozen_string_literal: true

module RDoculous
  module MarkdownFiles
    class TextPage < Data.define(:file, :counterpart)
      def path = counterpart.page

      def blocks = [*source, *text.blocks]

      private def source = counterpart.sources.file(file.relative_name)

      private def text = FileText.of(file, counterpart)
    end
  end
end
