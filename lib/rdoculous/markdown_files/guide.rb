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
      SANITIZER = GitHubMarkdown::Sanitizer.new(filters: [*GitHubMarkdown::RootedUrls.all(GitHubMarkdown::Allowlist::CONFIG), GitHubMarkdown::Classes.new, *GitHubMarkdown::Screen.all, PageUrls.new])

      def self.of(document, file, counterpart) = new(document:, rendering: GitHubMarkdown::Rendering.new(document:, path: counterpart.page, file:), counterpart:)

      def blocks = document.origin.reading { Sight.new(html:).of(led.root) }

      def href(url) = counterpart.of(rendering.link(url))

      def lead(url) = rendering.lead(url)

      def root(url) = rendering.root(url)

      def note(url) = rendering.note(url)

      private def led = document.written.tap { it.lead_from(self) }

      private def html = VisibleHtml.new(SANITIZER, page: rendering.path, counterpart:)
    end
  end
end
