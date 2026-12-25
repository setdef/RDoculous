# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: MIT-0
#++

module RDoculous
  module MarkdownFiles
    class Manuscript < Data.define(:blocks)
      # Without prefer_fenced, only its indentation can mark code in a list.
      OPTIONS = GitHubMarkdown::OPTIONS.merge(render: GitHubMarkdown::OPTIONS.fetch(:render).merge(prefer_fenced: true)).freeze

      def text = Nodes.holding(:document, blocks).to_commonmark(options: OPTIONS)
    end
  end
end
