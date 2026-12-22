# frozen_string_literal: true

module RDoculous
  class Fragment < Data.define(:text)
    # The HTML standard leads these to the top of any page.
    TOP = /\A(?:top)?\z/i

    def self.of(href) = new(text: href[/#(.*)/m, 1].to_s)

    def reaches?(anchors) = TOP.match?(text) || names.intersect?(anchors.to_a)

    private def names = [text, PercentEscapes.read(text)]
  end
end
