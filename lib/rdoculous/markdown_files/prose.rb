# frozen_string_literal: true

module RDoculous
  module MarkdownFiles
    class Prose < Data.define(:formatter, :counterpart, :depth)
      DEEPEST = 6

      # A comment, a script, or a style sheet in raw HTML is there for a
      # browser, and no reader of the page sees it. The allowlist needs the
      # screens, since it lets through any video.
      SANITIZER = GitHubMarkdown::Sanitizer.new(filters: [*GitHubMarkdown::Screen.all, PageUrls.new])

      # RDoc warned of each reference that leads nowhere when it wrote the
      # page, so the formatter of the Markdown file doesn't.
      def self.of(path, context, pages) = new(formatter: RDoc::Markup::ToHtmlCrossref.new(path, context, warn_missing_rdoc_ref: false), counterpart: Counterpart.new(page: path, pages:))

      def initialize(formatter:, counterpart:, depth: 0) = super

      def self.depth(level, levels) = level - levels.min.to_i

      def under(level, document) = with(depth: Prose.depth(level, document.table_of_contents.map(&:level))).blocks([document])

      def blocks(parts) = parts.flat_map { Block.of(it).nodes(self) }

      def phrase(text) = inline("<p>#{formatter.to_html(text)}</p>")

      def paragraph(element) = inline(RDoc::Markup::Document.new(element).accept(formatter))

      def language(code) = formatter.parseable?(code) ? "ruby" : ""

      def heading(level, text) = Nodes.heading([level + depth, DEEPEST].min, phrase(text))

      def raw(html) = [SANITIZER.clean(html, counterpart:).strip].reject(&:empty?).map { Nodes.html(it) }

      private def inline(html) = InlineHtml.nodes(html, counterpart)
    end
  end
end
