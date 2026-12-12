# frozen_string_literal: true

module RDoculous
  class GitHubMarkdown
    class Classes < HTMLPipeline::NodeFilter
      SELECTOR = Selma::Selector.new(match_element: "[class]")

      def initialize(allowed = Allowlist::CLASSES)
        super()
        @allowed = allowed
      end

      def selector = SELECTOR

      def handle_element(element) = ClassList.new(element:, allowed: @allowed).keep
    end
  end
end
