# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: MIT-0
#++

require "selma"

module RDoculous
  module HtmlPage
    class LedUrls
      ATTRIBUTES = GitHubMarkdown::UrlAttributes.new.names.freeze

      SELECTOR = Selma::Selector.new(match_element: ATTRIBUTES.map { "[#{it}]" }.join(", "))

      def self.in(html, &) = Selma::Rewriter.new(sanitizer: nil, handlers: [new(&)]).rewrite(html)

      def initialize(&lead) = @lead = lead

      def selector = SELECTOR

      def handle_element(element) = UrlAttribute.of(element, ATTRIBUTES).each { it.map_urls(&@lead) }
    end
  end
end
