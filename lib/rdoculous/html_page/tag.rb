# frozen_string_literal: true

require "cgi/escape"

module RDoculous
  module HtmlPage
    class Tag < Data.define(:name, :attributes)
      URL_ATTRIBUTES = (GitHubMarkdown::UrlAttributes.new.names - %w[href srcset]).freeze

      def self.all(html) = Reader.new.read(html)

      def self.urls(html) = all(html).flat_map(&:urls)

      # lol-html gives an attribute's value as the page writes it, with its
      # character references unread.
      def self.of(element) = new(name: element.tag_name, attributes: element.attributes.transform_values { CGI.unescapeHTML(it) })

      def href = (attributes["href"] if link?)

      def urls = [href, *attributes.values_at(*URL_ATTRIBUTES), *srcset].compact

      def anchors = [attributes["id"], (attributes["name"] if link?)].compact

      private def srcset = Srcset.new(text: attributes.fetch("srcset", "")).urls

      private def link? = name == "a"
    end
  end
end
