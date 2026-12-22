# frozen_string_literal: true

module RDoculous
  module MarkdownFiles
    module Block
      class List < Data.define(:element)
        def nodes(prose) = [ItemList.new(type:, items: items.map { it.blocks(prose) }).node]

        private def items = element.items.each_with_index.map { |item, place| Item.new(element: item, place:, kind:) }

        private def type = (kind == :NUMBER) ? :ordered : :bullet

        private def kind = element.type
      end
    end
  end
end
