# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: MIT-0
#++

require "selma"

module RDoculous
  module MarkdownFiles
    class InlineHtml
      class Voids < Data.define(:open)
        # InlineHtml can't select these: selma 0.5.4 raises an error at an
        # element without an end tag when the handler has on_end_tag.
        SELECTOR = Selma::Selector.new(match_element: "br, img")

        def selector = SELECTOR

        def handle_element(element) = open.add(Void.new(attributes: HtmlPage::Tag.of(element).attributes).node)
      end
    end
  end
end
