# frozen_string_literal: true

module RDoculous
  module MarkdownFiles
    class PageList < Data.define(:names, :destinations)
      def blocks = LinkList.new(title: names.title, links:).blocks

      private def links = names.to_a.to_h { |path, name| [destinations.to(path), name] }
    end
  end
end
