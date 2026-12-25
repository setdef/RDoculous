# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: MIT-0
#++

module RDoculous
  class GitHubMarkdown
    class FrontMatter < Data.define(:node)
      DELIMITER = "---"

      def self.rewrite(root) = all(root).each(&:show)

      def self.all(root) = root.walk.select { it.type == :frontmatter }.map { new(node: it) }

      def show = node.replace(shown)

      private def shown = Commonmarker::Node.new(:html_block).tap { it.literal = html }

      private def html = Text.new(literal: node.literal).html
    end
  end
end
