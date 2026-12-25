# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: MIT-0
#++

require "cgi/escape"
require "selma"

module RDoculous
  module MarkdownFiles
    class InlineHtml
      SELECTOR = Selma::Selector.new(match_element: "a, code, del, em, strong, sup", match_text_within: "p")

      def self.nodes(html, counterpart) = OpenNodes.new.tap { |open| rewriter(open, counterpart).rewrite(html) }.nodes

      def self.rewriter(open, counterpart) = Selma::Rewriter.new(sanitizer: nil, handlers: [new(open, counterpart), Voids.new(open:)])

      def initialize(open, counterpart)
        @open = open
        @counterpart = counterpart
      end

      def selector = SELECTOR

      def handle_element(element) = @open.open(Span.of(element).node(@counterpart))

      def on_end_tag(_end_tag) = @open.close

      def handle_text_chunk(chunk) = @open.write(CGI.unescapeHTML(chunk.to_s))
    end
  end
end
