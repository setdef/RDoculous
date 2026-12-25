# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: MIT-0
#++

require "commonmarker"

module RDoculous
  module MarkdownFiles
    class ListItem < Data.define(:blocks)
      def node = ListItem.empty.tap { |item| blocks.each { item.append_child(it) } }

      def tight? = blocks.count { it.type != :list } < 2

      def self.empty
        # commonmarker 3.0.1 can't make a list's item, so this takes one from a
        # parsed list.
        Commonmarker.parse("-").first_child.first_child
      end
    end
  end
end
