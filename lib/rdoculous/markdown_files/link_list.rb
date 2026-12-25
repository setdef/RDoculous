# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: MIT-0
#++

module RDoculous
  module MarkdownFiles
    class LinkList < Data.define(:title, :links)
      def blocks = Outline.sections({ title => ItemList.new(type: :bullet, items:).blocks })

      private def items = links.map { |url, name| [Nodes.reference(url, name)] }
    end
  end
end
