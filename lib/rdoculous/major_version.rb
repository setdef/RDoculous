# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later
#++

module RDoculous
  class MajorVersion < Data.define(:major)
    def self.of(version) = new(major: version.release.canonical_segments.first.to_i)

    def folder = SiteFolder.new(["v#{major}"])
  end
end
