# frozen_string_literal: true

module RDoculous
  module MarkdownFiles
    class IndexPage < Data.define(:index, :counterpart)
      def path = index.path

      def blocks = Outline.titled(index.full_name, [list])

      private def list = ItemList.new(type: :bullet, items:).node

      private def items = index.entries.map { [Nodes.reference(url(it), it.plain_title)] }

      private def url(entry) = counterpart.of(index.href(entry.path))
    end
  end
end
