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

      def handle_element(element) = PageUrls.lead(element, context.fetch(:counterpart))

      def self.lead(element, counterpart) = element["href"] = counterpart.of(element["href"].to_s)
    end
  end
end
