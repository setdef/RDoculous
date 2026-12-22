# frozen_string_literal: true

module RDoculous
  module MarkdownFiles
    class LinkList < Data.define(:title, :links)
      def blocks = Outline.titled(title, [ItemList.new(type: :bullet, items:).node])

      private def items = links.map { |url, name| [Nodes.reference(url, name)] }
    end
  end
end
