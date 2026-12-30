# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: MIT-0
#++

module RDoculous
  module MarkdownFiles
    module Writing
      # Without prefer_fenced, only its indentation can mark code in a list.
      OPTIONS = GitHubMarkdown::OPTIONS.merge(render: GitHubMarkdown::OPTIONS.fetch(:render).merge(prefer_fenced: true)).freeze

      def self.of(node) = node.to_commonmark(options: OPTIONS)
    end
  end
end
