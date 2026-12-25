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
        @attributes = UrlAttributes.new(allowlist).by_element
      end

      def selector = Selma::Selector.new(match_element: @attributes.flat_map { |element, names| names.map { "#{element}[#{it}]" } }.join(", "))

      def handle_element(element) = @attributes.fetch(element.tag_name).each { RelativeUrls.lead(element, it) }

      def self.lead(element, name) = (element[name] = led(name, element[name].to_s) if element.has_attribute?(name))

      private_class_method def self.led(name, value) = UrlAttributes.value(name, value).map_urls { BARE.match?(it) ? "./#{it}" : it }
    end
  end
end
