# frozen_string_literal: true

module RDoculous
  class AnchorList < Data.define(:headings, :ids)
    def self.of(heading, ids) = new(headings: [heading], ids:)

    def to_a = ids.empty? ? [] : [*headings, *ids]
  end
end
