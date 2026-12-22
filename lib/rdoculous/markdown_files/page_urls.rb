# frozen_string_literal: true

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
