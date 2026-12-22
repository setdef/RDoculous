# frozen_string_literal: true

module RDoculous
  module MarkdownFiles
    class IndexPage < Data.define(:index, :counterpart)
      def path = index.path

      def blocks = LinkList.new(title: index.full_name, links:).blocks

      private def links = index.entries.to_h { [url(it), it.plain_title] }

      private def url(entry) = counterpart.of(index.href(entry.path))
    end
  end
end
