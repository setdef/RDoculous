# frozen_string_literal: true

module RDoculous
  class MajorVersion < Data.define(:major)
    def self.of(version) = new(major: version.release.canonical_segments.first.to_i)

    def folder = SiteFolder.new(["v#{major}"])
  end
end
