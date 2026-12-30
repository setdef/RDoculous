# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: MIT-0
#++

require "html_pipeline"
require "selma"

module RDoculous
  module MarkdownFiles
    class PageUrls < HTMLPipeline::NodeFilter
      SELECTOR = Selma::Selector.new(match_element: "a[href]")

      def selector = SELECTOR

      # The sanitizer can have removed the href that the selector matched.
      def handle_element(element) = element["href"]&.then { element["href"] = context.fetch(:counterpart).of(it) }
    end
  end
end
