# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later
#++

module RDoculous
  class MinorVersion < Data.define(:major, :minor)
    def self.of(version)
      # RubyGems drops trailing zeros, so 1.0.0 has no minor segment.
      major, minor = version.release.canonical_segments
      new(major: major.to_i, minor: minor.to_i)
    end

    def folder = SiteFolder.new(["v#{major}.#{minor}"])
  end
end
