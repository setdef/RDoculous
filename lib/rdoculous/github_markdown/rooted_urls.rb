# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: MIT-0
#++

module RDoculous
  class GitHubMarkdown
    class RootedUrls < HTMLPipeline::NodeFilter
      def self.all(allowlist) = UrlAttributes.new(allowlist).names.map { new(it) }

      def initialize(attribute)
        super()
        @attribute = attribute
        @selector = Selma::Selector.new(match_element: "[#{attribute}]")
      end

      attr_reader :selector

      def handle_element(element) = (element[@attribute] = led(element[@attribute].to_s) if element.has_attribute?(@attribute))

      private def led(value) = UrlAttributes.value(@attribute, value).map_urls { RootUrl.new(text: it, page: context.fetch(:page)).relative }
    end
  end
end
