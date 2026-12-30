# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: MIT-0
#++

module RDoculous
  class GitHubMarkdown
    class CheckboxParagraph < Data.define(:node)
      def checkbox? = ParagraphTag.new(node:).beside_checkbox?

      def show = (node.prepend_child(taken_checkbox) if checkbox?)

      private def taken_checkbox = TaskItem.new(node: node.parent).give_up_checkbox
    end
  end
end
