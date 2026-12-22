# frozen_string_literal: true

module RDoculous
  class GitHubMarkdown
    class Document < RDoc::Markup::Document
      attr_reader :origin

      # commonmarker refuses a file whose parts nest too deep, so the text is
      # parsed as RDoc reads the file, which leaves such a file out.
      def initialize(text, origin)
        super()
        @text = text
        @origin = origin
        @shown = Tree.new(Rewrites.rewrite(CONVERTER.parse(text)))
      end

      def accept(visitor) = visitor.is_a?(RDoc::Markup::ToHtmlCrossref) ? Rendering.of(self, visitor).html.then { visitor.note_page(it) } : super

      def headings = @shown.headings

      def title = headings.first&.html

      def html(page:) = origin.html(@shown.root, page:)

      def anchor(fragment) = page_ids.anchor(fragment)

      def lead_from(rendering) = origin.reading { @shown.lead_from(rendering) }

      def written = Tree.new(CONVERTER.parse(@text).tap { FrontMatter.quote(it) })

      private def page_ids = @page_ids ||= PageIds.of(html(page: Page::MAIN))
    end
  end
end
