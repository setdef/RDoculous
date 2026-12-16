# frozen_string_literal: true

require "selma"

module RDoculous
  module HtmlPage
    class Tag
      class Reader
        SELECTOR = Selma::Selector.new(match_element: %w[href srcset id name].concat(Tag::URL_ATTRIBUTES).map { "[#{it}]" }.join(", "))

        def initialize = @tags = []

        def read(html) = @tags.tap { Selma::Rewriter.new(sanitizer: nil, handlers: [self]).rewrite(html) }

        def selector = SELECTOR

        def handle_element(element) = @tags << Tag.of(element)
      end
    end
  end
end
