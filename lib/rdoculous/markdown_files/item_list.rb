# frozen_string_literal: true

module RDoculous
  module MarkdownFiles
    class ItemList < Data.define(:type, :items)
      def blocks = items.empty? ? [] : [node]

      private def node = Nodes.holding(:list, all.map(&:node), type:, start: 1, tight: tight?)

      private def tight? = all.all?(&:tight?)

      private def all = items.map { ListItem.new(blocks: it) }
    end
  end
end
