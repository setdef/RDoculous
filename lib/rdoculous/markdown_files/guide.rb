# frozen_string_literal: true

module RDoculous
  module MarkdownFiles
    class Guide < Data.define(:document, :rendering, :counterpart)
      # A page's sanitizer without the prefix of its ids, which keeps them from
      # being the theme's, since a Markdown file has no theme.
      SANITIZER = GitHubMarkdown::Sanitizer.new(filters: [*GitHubMarkdown::RootedUrls.all(GitHubMarkdown::Allowlist::CONFIG), GitHubMarkdown::Classes.new, *GitHubMarkdown::Screen.all, PageUrls.new])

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
