# frozen_string_literal: true

require "selma"

module RDoculous
  module HtmlPage
    class Tag
      class Noscripts
        SELECTOR = Selma::Selector.new(match_element: "noscript", match_text_within: "noscript")

        def initialize = @texts = []

        def tags = @texts.flat_map { Reader.new.read(it) }

        def selector = SELECTOR

        def handle_element(_element) = @texts << String.new(encoding: Encoding::UTF_8)

        def handle_text_chunk(chunk) = @texts.last << chunk.to_s
      end
    end
  end
end
