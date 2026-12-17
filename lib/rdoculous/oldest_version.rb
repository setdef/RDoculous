# frozen_string_literal: true

module RDoculous
  class OldestVersion < Data.define(:version)
    def self.of(text) = new(Gem::Version.new(text))

    def self.readable?(text) = Gem::Version.correct?(text) && !text.strip.empty?

    def admits?(tag) = tag.version >= version
  end
end
