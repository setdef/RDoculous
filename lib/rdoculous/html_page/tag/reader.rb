# frozen_string_literal: true

require "selma"

module RDoculous
  module HtmlPage
    class Tag
      class Reader
        SELECTOR = Selma::Selector.new(match_element: %w[href srcset id name].concat(Tag::URL_ATTRIBUTES).map { "[#{it}]" }.join(", "))

        def initialize = @tags = []

        # lol-html reads what a noscript holds as text, as a browser with
        # scripting on does, so the tags in it come from reading that text
        # as HTML, as a browser with scripting off does.
        def read(html)
          noscripts = Noscripts.new
          rewrite(html, noscripts)
          @tags + noscripts.tags
        end

        def selector = SELECTOR

        def handle_element(element) = @tags << Tag.of(element)

        private def rewrite(html, noscripts) = Selma::Rewriter.new(sanitizer: nil, handlers: [self, noscripts]).rewrite(html)
      end
    end
  end
end
