# frozen_string_literal: true

module RDoculous
  class GitHubMarkdown
    class Clobbering < HTMLPipeline::NodeFilter
      SELECTOR = Selma::Selector.new(match_element: "[id], [name]")

      ATTRIBUTES = %w[id name].freeze

      def selector = SELECTOR

      def handle_element(element) = ATTRIBUTES.each { Place.new(element:, attribute: it).prefix }
    end
  end
end
