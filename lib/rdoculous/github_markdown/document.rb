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
        @shown = Tree.new(Rewrites.rewrite(CONVERTER.parse(text)))
      end

      def accept(visitor) = visitor.is_a?(RDoc::Markup::ToHtmlCrossref) ? Rendering.of(self, visitor).html.then { visitor.titled(visitor.note_page(it)) } : super

      def headings = @shown.headings

      def title = headings.first&.html

      def introduction = Introduction.new(root: @shown.root).to_s

      def html(page:) = origin.html(@shown.root, page:)

      def anchor(fragment) = page_ids.anchor(fragment)

      def lead_from(rendering) = origin.reading { @shown.lead_from(rendering) }

      def written = Tree.new(CONVERTER.parse(@text))

      private def page_ids = @page_ids ||= PageIds.of(html(page: Page::MAIN))
    end
  end
end
