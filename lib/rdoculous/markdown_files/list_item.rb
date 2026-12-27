# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: MIT-0
#++

module RDoculous
  module MarkdownFiles
    class ListItem < Data.define(:blocks)
      def node = GitHubMarkdown::EmptyItem.node.tap { |item| blocks.each { item.append_child(it) } }

      def tight? = blocks.count { it.type != :list } < 2
    end
  end
end
