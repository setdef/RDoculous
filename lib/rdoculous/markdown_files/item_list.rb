# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: MIT-0
#++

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
