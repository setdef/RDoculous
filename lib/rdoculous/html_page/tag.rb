# frozen_string_literal: true

require "cgi/escape"

module RDoculous
  module HtmlPage
    class Tag < Data.define(:name, :attributes)
      # RDoc escapes every < in a page's text, so outside a comment, a
      # script, and a style sheet, a < starts a tag. Ruby's standard
      # library has no HTML parser, and Nokogiri has no precompiled gem for
      # Windows on Arm (aarch64-mingw-ucrt).
      HIDDEN = %r{<!--.*?-->|<(script|style)\b.*?</\1\s*>}mi

      PATTERN = %r{<([a-z][a-z\d-]*)((?:\s+[^\s"'>/=]+(?:\s*=\s*(?:"[^"]*"|'[^']*'|[^\s"'=<>`]+))?)*)\s*/?>}i

      ATTRIBUTE = %r{([^\s"'>/=]+)(?:\s*=\s*(?:"([^"]*)"|'([^']*)'|([^\s"'=<>`]+)))?}

      def self.all(html) = html.split(HIDDEN).flat_map { in_text(it) }

      def self.urls(html) = all(html).flat_map(&:urls)

      def self.in_text(text) = text.scan(PATTERN).map { |name, attributes| of(name.to_s, attributes.to_s) }

      def self.of(name, text) = new(name: name.downcase, attributes: attributes(text))

      def self.attributes(text) = text.scan(ATTRIBUTE).to_h { |name, *values| [name.to_s.downcase, value(values)] }

      def self.value(values) = CGI.unescapeHTML(values.join)

      def href = (attributes["href"] if link?)

      def urls = [href, attributes["src"], *srcset].compact

      def anchors = [attributes["id"], (attributes["name"] if link?)].compact

      private def srcset = Srcset.new(text: attributes.fetch("srcset", "")).urls

      private def link? = name == "a"
    end
  end
end
