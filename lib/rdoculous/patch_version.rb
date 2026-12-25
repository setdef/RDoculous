# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later
#++

module RDoculous
  class PatchVersion < Data.define(:segments)
    SEGMENTS = 3

    def self.of(version) = new(segments: version.release.canonical_segments.map(&:to_i))

    def folder = SiteFolder.new(["v#{numbers.join('.')}"])

    private def numbers
      # RubyGems drops trailing zeros, so 1.0.0 has one segment.
      Array.new([segments.size, SEGMENTS].max) { segments.fetch(it, 0) }
    end
  end
end
