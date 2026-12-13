# frozen_string_literal: true

module RDoculous
  class Calls < Data.define(:all)
    NONE = new(all: [])

    def self.of(settings) = NONE.inside(settings)

    def inside(settings) = with(all: [*all, *settings.map { Call.of(it) }].sort_by(&:place))

    def folder(path) = apply(AnchorText.folder(path)).humanized

    def apply(anchor) = all.reduce(anchor) { |text, call| call.apply(text) }
  end
end
