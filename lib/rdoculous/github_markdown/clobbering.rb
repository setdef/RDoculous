# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: MIT-0
#++

module RDoculous
  class GitHubMarkdown
    class Clobbering < HTMLPipeline::NodeFilter
      ATTRIBUTES = %w[id name].freeze

      # RDoc's older ids aren't the theme's, and no script or style sheet finds an
      # <a> by its name as it does an element by its id.
      SELECTOR = Selma::Selector.new(match_element: ATTRIBUTES.map { "[#{it}]:not(a), a[#{it}]:not(.#{RDocAnchor::CLASS})" }.join(", "))

      def selector = SELECTOR

      def handle_element(element) = ATTRIBUTES.each { Place.new(element:, attribute: it).prefix }
    end
  end
end
