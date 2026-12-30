# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later
#++

module RDoculous
  class GemSet
    class ListText < Data.define(:list, :path)
      def text = MarkdownFiles::Manuscript.new(blocks:).text

      private def blocks = MarkdownFiles::Outline.titled(list.title, items.blocks)

      private def items = MarkdownFiles::ItemList.new(type: :bullet, items: links.map { [it.paragraph] })

      private def links = list.in_order.map { EntryLink.new(entry: it, page: path) }
    end
  end
end
