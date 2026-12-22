# frozen_string_literal: true

require "cgi/escape"
require "selma"

module RDoculous
  module MarkdownFiles
    class InlineHtml
      SELECTOR = Selma::Selector.new(match_element: "a, code, del, em, strong, sup", match_text_within: "p")

      # The type of the node of each element but a link's. Markdown has none
      # for sup, which RDoc writes around a link to a footnote.
      TYPES = { "code" => :code, "del" => :strikethrough, "em" => :emph, "strong" => :strong }.freeze

      def self.nodes(html, counterpart) = OpenNodes.new.tap { |open| rewriter(open, counterpart).rewrite(html) }.nodes

      def self.rewriter(open, counterpart) = Selma::Rewriter.new(sanitizer: nil, handlers: [new(open, counterpart), Voids.new(open:)])

      def initialize(open, counterpart)
        @open = open
        @counterpart = counterpart
      end

      def selector = SELECTOR

      def handle_element(element) = HtmlPage::Tag.of(element).then { start(it.name, it.href) }

      def on_end_tag(_end_tag) = @open.close

      def handle_text_chunk(chunk) = @open.write(CGI.unescapeHTML(chunk.to_s))

      private def start(name, href) = @open.open(link(href) || marked(name))

      private def link(href) = href&.then { Nodes.link(@counterpart.of(it), []) }

      private def marked(name) = TYPES[name]&.then { Commonmarker::Node.new(it) }
    end
  end
end
