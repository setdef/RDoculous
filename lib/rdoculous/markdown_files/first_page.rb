# frozen_string_literal: true

module RDoculous
  module MarkdownFiles
    class FirstPage < Data.define(:link, :file)
      def entry = [url, link.name]

      private def url = file.taken? ? link.path : file.path
    end
  end
end
