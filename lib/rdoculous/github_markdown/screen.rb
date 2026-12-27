# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: MIT-0
#++

module RDoculous
  class GitHubMarkdown
    class Screen < HTMLPipeline::NodeFilter
      KINDS = { "input" => Field, "video" => Video }.freeze

      def self.all = KINDS.map { |element, kind| new(element, kind) }

      def initialize(selector, kind)
        super()
        @selector = Selma::Selector.new(match_element: selector)
        @kind = kind
      end

      attr_reader :selector

      def handle_element(element) = @kind.new(element:).screen
    end
  end
end
