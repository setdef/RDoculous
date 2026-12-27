# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: MIT-0
#++

module RDoculous
  class GitHubMarkdown
    class CheckboxParagraph < Data.define(:node)
      def self.rewrite(root) = all(root).each(&:show)

      def self.all(root) = VideoParagraph.paragraphs(root).map { new(node: it) }.select(&:checkbox?)

      def checkbox? = ParagraphTag.new(node:).beside_checkbox?

      def show = node.prepend_child(TaskItem.new(node: node.parent).give_up_checkbox)
    end
  end
end
