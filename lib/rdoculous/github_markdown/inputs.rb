# frozen_string_literal: true

module RDoculous
  class GitHubMarkdown
    class Inputs < HTMLPipeline::NodeFilter
      SELECTOR = Selma::Selector.new(match_element: "input")

      def initialize(field = Field)
        super()
        @field = field
      end

      def selector = SELECTOR

      def handle_element(element) = @field.new(element:).drop
    end
  end
end
