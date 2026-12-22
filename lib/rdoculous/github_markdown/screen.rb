# frozen_string_literal: true

module RDoculous
  class GitHubMarkdown
    class Screen < HTMLPipeline::NodeFilter
      # The elements a page may hold only some of, each with the kind of
      # object that screens one of them.
      KINDS = { "input" => Field, "video" => Video }.freeze

      def self.all = KINDS.map { |element, kind| new(element, kind) }

      def initialize(element, kind)
        super()
        @selector = Selma::Selector.new(match_element: element)
        @kind = kind
      end

      attr_reader :selector

      def handle_element(element) = @kind.new(element:).screen
    end
  end
end
