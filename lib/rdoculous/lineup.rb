# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later
#++

module RDoculous
  module Lineup
    NAMED = {
      "major" => TrunkAndReleases.new(Series.new(MajorVersion)),
      "minor" => TrunkAndReleases.new(Series.new(MinorVersion)),
      "patch" => TrunkAndReleases.new(Series.new(PatchVersion)),
      "latest-and-trunk" => TrunkAndReleases.new(NoSeries::NONE),
      "trunk" => TrunkAlone.new,
      "latest" => LatestAlone.new(NoSeries::NONE),
    }.freeze
  end
end
