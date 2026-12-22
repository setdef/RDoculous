# frozen_string_literal: true

require "commonmarker"

module RDoculous
  module MarkdownFiles
    class ItemList < Data.define(:type, :items)
      def node = Nodes.holding(:list, items.map { ItemList.item(it) }, type:, start: 1, tight:)

      private def tight = items.all? { ItemList.tight?(it) }

      # commonmarker 3.0.1 makes every kind of node by its name but a list's
      # item, so each item is the empty one of a parsed list.
      def self.item(blocks) = Commonmarker.parse("-").first_child.first_child.tap { |item| blocks.each { item.append_child(it) } }

      def self.tight?(blocks) = blocks.count { it.type != :list } < 2
    end
  end
end
