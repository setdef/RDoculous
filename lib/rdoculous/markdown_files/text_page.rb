# frozen_string_literal: true

module RDoculous
  module MarkdownFiles
    class TextPage < Data.define(:file, :counterpart)
      def path = counterpart.page

      def blocks = FileText.of(file, counterpart).blocks
    end
  end
end
