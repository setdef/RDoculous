# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: MIT-0
#++

module RDoculous
  module MarkdownFiles
    class Prose < Data.define(:formatter, :counterpart)
      def self.of(context, counterpart) = new(formatter: context.formatter.on_another_page(counterpart.page), counterpart:)

      def blocks(parts) = parts.flat_map { Block.of(it).nodes(self) }

      def phrase(text) = inline("<p>#{formatter.to_html(text)}</p>")

      def paragraph(element) = inline(RDoc::Markup::Document.new(element).accept(formatter))

      def language(code) = ("ruby" if formatter.parseable?(code))

      def heading(level, text) = Nodes.heading(level.clamp(Headings::LEVELS), phrase(text))

      private def inline(html) = InlineHtml.nodes(html, counterpart)
    end
  end
end
