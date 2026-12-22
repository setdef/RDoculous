# frozen_string_literal: true

module RDoculous
  module MarkdownFiles
    class Untold < Data.define(:title)
      def path = Page::MAIN

      def blocks = [Nodes.paragraph([Nodes.text("This is the API documentation for #{title}.")])]
    end
  end
end
