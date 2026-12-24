# frozen_string_literal: true

module RDoculous
  module MarkdownFiles
    class PageFiles < Data.define(:urls)
      NONE = new(urls: {})

      def of(page) = urls[page]
    end
  end
end
