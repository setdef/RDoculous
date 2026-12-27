# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: MIT-0
#++

module RDoculous
  class GitHubMarkdown
    class RelativeUrls < HTMLPipeline::NodeFilter
      # selma 0.5.4 removes a relative URL without a slash. One that is only a
      # query leads to its page, and ./ would lead it to the folder.
      BARE = %r{\A[^:/#?][^:/#]*\z}

      def initialize(allowlist = Allowlist::CONFIG)
        super()
        @attributes = UrlAttributes.new(allowlist)
      end

      def selector = @attributes.selector

      def handle_element(element) = @attributes.of(element).each { |attribute| attribute.map_urls { RelativeUrls.led(it) } }

      def self.led(url) = BARE.match?(url) ? "./#{url}" : url
    end
  end
end
