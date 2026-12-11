# frozen_string_literal: true

require "uri"

module RDoculous
  class Fragment < Data.define(:text)
    # The fragments that lead to the top of any page, in the HTML standard's
    # "find a potential indicated element": none, an empty one, and top.
    TOP = /\A(?:top)?\z/i

    def self.of(href) = new(text: href[/#(.*)\z/m, 1].to_s)

    def reaches?(anchors) = TOP.match?(text) || names.intersect?(anchors.to_a)

    private def names = [text, URI.decode_uri_component(text)]
  end
end
