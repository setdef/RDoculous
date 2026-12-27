# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: MIT-0
#++

module RDoculous
  class GitHubMarkdown
    class RDocHeadings
      # commonmarker writes each of these with a backslash that RDoc would keep
      # in the heading's id.
      ESCAPED = /\\([&#~])/

      def initialize
        # RDoc takes longer to read one heading than commonmarker takes to
        # render a page, and most versions of a page have the same headings.
        @anchors = {}
      end

      def anchors(node) = read(node.to_commonmark(options: OPTIONS).gsub(ESCAPED) { $1 })

      private def read(markdown) = @anchors[markdown] ||= RDoc::Markdown.parse(markdown).table_of_contents.map { RDocAnchor.of(it) }
    end
  end
end
