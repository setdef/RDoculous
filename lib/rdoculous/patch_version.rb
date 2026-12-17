# frozen_string_literal: true

module RDoculous
  class PatchVersion < Data.define(:segments)
    SEGMENTS = 3

    def self.of(version) = new(segments: version.release.canonical_segments.map(&:to_i))

    def folder = SiteFolder.new(["v#{numbers.join('.')}"])

    # RubyGems drops a version's trailing zeros from its canonical segments,
    # so 1.0.0 has one segment, which the folder writes as three.
    private def numbers = Array.new([segments.size, SEGMENTS].max) { segments.fetch(it, 0) }
  end
end
