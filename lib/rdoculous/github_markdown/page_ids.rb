# frozen_string_literal: true

require "uri"

module RDoculous
  class GitHubMarkdown
    class PageIds < Data.define(:names)
      # An id or a name with the prefix, in a tag of the page.
      ATTRIBUTE = /\s(?:id|name)="#{ID_PREFIX}([^"]*)"/

      def self.of(html) = new(names: html.scan(ATTRIBUTE).flatten)

      def anchor(fragment)
        names.include?(URI.decode_uri_component(fragment)) ? "#{ID_PREFIX}#{fragment}" : fragment
      rescue ArgumentError
        fragment
      end
    end
  end
end
