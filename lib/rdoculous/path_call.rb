# frozen_string_literal: true

module RDoculous
  class PathCall < Data.define(:pattern, :text, :place)
    def self.from(strings, place:) = new(pattern: strings.fetch(0), text: strings.fetch(1), place:)

    def within(folders) = with(pattern: File.join(*folders, pattern))

    def apply(anchor) = Glob.match?(pattern, anchor.path) ? anchor.call(text) : anchor
  end
end
