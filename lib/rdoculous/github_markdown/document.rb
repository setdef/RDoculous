# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: MIT-0
#++

module RDoculous
  class GitHubMarkdown
    class Document < RDoc::Markup::Document
      attr_reader :origin

      def initialize(text, origin)
        super()
        @text = text
        @origin = origin
        # commonmarker raises when a file's parts nest too deep, and RDoculous
        # leaves out only a file that raises while RDoc reads it.
        @root = parsed
      end

      def accept(visitor) = visitor.is_a?(RDoc::Markup::ToHtmlCrossref) ? Rendering.of(self, visitor).html.then { visitor.titled(visitor.note_page(it)) } : super

      def headings = Nodes.of(@root, :heading).map { Heading.of(it) }

      def title = headings.first&.html

      def introduction = Introduction.new(root: @root).to_s

      def html = origin.html(@root)

      def anchor(fragment) = page_ids.anchor(fragment)

      def led_html(leading) = origin.html(led(leading))

      def written = CONVERTER.parse(@text)

      private def parsed = RDocAnchors.new(@text).put_in(Rewrites.rewrite(CONVERTER.parse(@text)))

      private def led(leading) = origin.reading { LedTree.new(leading:).of(parsed) }

      private def page_ids = @page_ids ||= PageIds.of(html)
    end
  end
end
