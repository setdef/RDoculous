# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: MIT-0
#++

require "selma"

module RDoculous
  module HtmlPage
    class LedUrls
      # Attributes that the sanitizer would remove lead nowhere on the page.
      ATTRIBUTES = GitHubMarkdown::UrlAttributes.new.freeze

      SELECTOR = ATTRIBUTES.selector

      def self.in(html, &) = Selma::Rewriter.new(sanitizer: nil, handlers: [new(&)]).rewrite(html)

      def initialize(&lead) = @lead = lead

      def selector = SELECTOR

      def handle_element(element) = ATTRIBUTES.of(element).each { lead(it) }

      private def lead(attribute) = attribute.map_urls { @lead.call(it, attribute.name) }
    end
  end
end
