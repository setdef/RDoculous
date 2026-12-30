# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: MIT-0
#++

module RDoculous
  module MarkdownFiles
    class Guide < Data.define(:document, :rendering, :counterpart)
      # As for a page, but without Clobbering, which keeps ids from being the
      # theme's: a Markdown file has no theme.
      SANITIZER = GitHubMarkdown::Sanitizer.new(filters: [GitHubMarkdown::Classes.new, *GitHubMarkdown::Screen.all])

      LINKS = PageLinks.new(sanitizer: SANITIZER)

      def self.of(document, file, counterpart) = new(document:, rendering: GitHubMarkdown::Rendering.new(document:, path: counterpart.page, file:), counterpart:)

      def blocks = document.origin.reading { Sight.new(html: VisibleHtml.new(SANITIZER)).of(root) }

      def href(url) = counterpart.of(rendering.link(url))

      def lead(url) = rendering.lead(url)

      private def root = led.tap { LINKS.unwrap_others(it) }

      private def led = GitHubMarkdown::LedTree.new(leading: self).of(document.written)
    end
  end
end
