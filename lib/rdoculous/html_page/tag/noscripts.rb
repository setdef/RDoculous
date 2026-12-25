# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: MIT-0
#++

require "selma"

module RDoculous
  module HtmlPage
    class Tag
      class Noscripts
        SELECTOR = Selma::Selector.new(match_element: "noscript", match_text_within: "noscript")

        def initialize = @texts = []

        def tags = @texts.flat_map { Reader.new.read(it) }

        def selector = SELECTOR

        # pym permit next-line StringLiteral: the empty string starts the text that chunks are added to, and text before them without a "<" starts no tag, so it changes no tag read from it
        def handle_element(_element) = @texts << +""

        def handle_text_chunk(chunk) = @texts.last << chunk.to_s
      end
    end
  end
end
