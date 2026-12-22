# frozen_string_literal: true

require "commonmarker"

module RDoculous
  module MarkdownFiles
    class ItemList < Data.define(:type, :items)
      def node = Nodes.holding(:list, items.map { ItemList.item(it) }, type:, start: 1, tight:)

      private def tight = items.all? { ItemList.tight?(it) }

      def self.item(blocks)
        # commonmarker 3.0.1 can't make a list's item, so this takes one from a
        # parsed list.
        Commonmarker.parse("-").first_child.first_child.tap { |item| blocks.each { item.append_child(it) } }
      end

      def self.tight?(blocks) = blocks.count { it.type != :list } < 2
    end
  end
end
