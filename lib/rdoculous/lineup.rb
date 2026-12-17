# frozen_string_literal: true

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
