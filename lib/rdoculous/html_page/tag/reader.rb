# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: MIT-0
#++

require "selma"

module RDoculous
  module HtmlPage
    class Tag
      class Reader
        SELECTOR = Selma::Selector.new(match_element: %w[href srcset id name].concat(Tag::URL_ATTRIBUTES).map { "[#{it}]" }.join(", "))

        def initialize = @tags = []

        def read(html)
          # selma reads what a <noscript> holds as text.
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
