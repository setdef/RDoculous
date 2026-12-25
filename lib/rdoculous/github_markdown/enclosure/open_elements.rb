# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: MIT-0
#++

module RDoculous
  class GitHubMarkdown
    class Enclosure
      class OpenElements
        # The innermost comes first.
        def initialize = @elements = []

        def start(element)
          return if element.alone? || !element.fits?(@elements)

          replaced_by(element).each { close(it) }
          @elements.unshift(element)
        end

        def finish(element) = element.alone? || reached?(element).tap { close(element) if it }

        def end_tags = @elements.map(&:end_tag).join

        private def replaced_by(element) = @elements.drop_while { element.passes?(it) }.first(1).select { element.replaces?(it) }

        private def reached?(element) = @elements.include?(element) && inside(element).none? { element.stopped_by?(it) }

        private def close(element) = @elements = inside(element).select { element.spares?(it) } + around(element)

        private def inside(element) = @elements.take_while { it != element }

        private def around(element) = @elements.drop_while { it != element }.drop(1)
      end
    end
  end
end
