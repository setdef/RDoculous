# frozen_string_literal: true

module RDoculous
  class GitHubMarkdown
    class Document < RDoc::Markup::Document
      # What each type of node that holds a URL is to a rendering.
      TARGETS = { link: Link, image: Image, html_block: RawHtml, html_inline: RawHtml }.freeze

      attr_reader :root, :origin, :targets

      def self.of(text, origin) = new(Rewrites.rewrite(CONVERTER.parse(text)), origin)

      def initialize(root, origin)
        super()
        @root = root
        @origin = origin
        @nodes = root.walk.group_by(&:type)
        @targets = TARGETS.flat_map { |type, kind| of(type, kind) }
      end

      def accept(visitor) = visitor.is_a?(RDoc::Markup::ToHtmlCrossref) ? Rendering.of(self, visitor).html.then { visitor.note_page(it) } : super

      def headings = nodes(:heading).map { Heading.of(it) }

      def title = headings.first&.html

      def html(page:) = origin.html(root, page:)

      def anchor(fragment) = page_ids.anchor(fragment)

      def lead_from(rendering) = origin.reading { targets.each { it.lead_from(rendering) } }

      private def page_ids = @page_ids ||= PageIds.of(html(page: Page::MAIN))

      private def of(type, kind) = nodes(type).map { kind.of(it) }

      private def nodes(type) = @nodes.fetch(type, [])
    end
  end
end
