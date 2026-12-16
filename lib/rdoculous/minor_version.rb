# frozen_string_literal: true

module RDoculous
  class MinorVersion < Data.define(:major, :minor)
    # RubyGems drops a version's trailing zeros from its canonical segments,
    # so 1.0.0 has no minor segment, as 1 has none, and 0 has no segment.
    def self.of(version)
      major, minor = version.release.canonical_segments
      new(major: major.to_i, minor: minor.to_i)
    end

    def folder = SiteFolder.new(["v#{major}.#{minor}"])
  end
end
