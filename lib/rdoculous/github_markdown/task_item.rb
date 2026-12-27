# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: MIT-0
#++

require "commonmarker"

module RDoculous
  class GitHubMarkdown
    class TaskItem < Data.define(:node)
      # commonmarker writes a task item's checkbox before all that the item
      # holds, and can't say whether it is checked. So this renders the item
      # without its blocks, and replaces it with a plain one.
      def give_up_checkbox
        item = plain
        checkbox = rendered
        node.replace(item)
        checkbox
      end

      private def plain = EmptyItem.node.tap { adopt(it) }

      private def adopt(item) = node.to_a.each { item.append_child(it) }

      private def rendered = Commonmarker::Node.new(:html_inline).tap { it.literal = html }

      private def html = CONVERTER.to_html(node).delete_prefix("<li>").delete_suffix("</li>\n")
    end
  end
end
