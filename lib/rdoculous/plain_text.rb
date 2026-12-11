# frozen_string_literal: true

module RDoculous
  class PlainText < Data.define(:nodes)
    def self.of(markup) = new(RDoc::Markup::InlineParser.new(markup).parse)

    def self.part(node) = node.is_a?(String) ? node : new(node[:children])

    def to_s = nodes.map { PlainText.part(it) }.join
  end
end
