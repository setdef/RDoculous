# frozen_string_literal: true

module RDoculous
  module MarkdownFiles
    class MarkupText < Data.define(:document, :prose)
      def blocks = prose.blocks([document])
    end
  end
end
