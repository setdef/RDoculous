# frozen_string_literal: true

module RDoculous
  class GitHubMarkdown
    class Enclosure
      # The sanitizer escapes each < and > in text and in attributes.
      TAG = %r{<(/?)([a-z][a-z0-9]*)[^<>]*>}i

      KINDS = { "" => StartTag, "/" => EndTag }.freeze

      def self.around(html) = new.around(html)

      def self.tag(text, slash, name) = KINDS.fetch(slash).new(text:, element: Element.named(name))

      def initialize = @open = OpenElements.new

      def around(html) = "#{read(html)}#{@open.end_tags}"

      private def read(html) = html.gsub(TAG) { Enclosure.tag(it, $1.to_s, $2.to_s).read(@open) }
    end
  end
end
