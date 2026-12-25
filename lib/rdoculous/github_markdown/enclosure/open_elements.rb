# frozen_string_literal: true

module RDoculous
  class GitHubMarkdown
    class Enclosure
      class OpenElements
        # The innermost comes first.
        def initialize = @elements = []

        def start(element) = (@elements.unshift(element) unless element.alone?)

        def finish(element) = element.alone? || reached?(element).tap { close(element) if it }

        def end_tags = @elements.map(&:end_tag).join

        private def reached?(element) = @elements.include?(element) && inside(element).none? { it.stops_the_end_of?(element) }

        private def close(element) = @elements = inside(element).select(&:outlasts_its_parent?) + around(element)

        private def inside(element) = @elements.take_while { it != element }

        private def around(element) = @elements.drop_while { it != element }.drop(1)
      end
    end
  end
end
