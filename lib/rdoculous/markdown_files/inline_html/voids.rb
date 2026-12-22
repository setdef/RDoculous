# frozen_string_literal: true

require "selma"

module RDoculous
  module MarkdownFiles
    class InlineHtml
      # The elements without an end tag have a reader of their own, since
      # selma 0.5.4 raises an error at one when its reader handles end tags.
      class Voids < Data.define(:open)
        SELECTOR = Selma::Selector.new(match_element: "br, img")

        def selector = SELECTOR

        def handle_element(element) = open.add(Void.new(attributes: HtmlPage::Tag.of(element).attributes).node)
      end
    end
  end
end
