# frozen_string_literal: true

module RDoculous
  class GitHubMarkdown
    class RawHtml < Data.define(:html)
      def self.of(node) = new(html: node.literal)

      def lead_from(rendering) = HtmlPage::Tag.urls(html).each { rendering.note(rendering.root(it)) }
    end
  end
end
