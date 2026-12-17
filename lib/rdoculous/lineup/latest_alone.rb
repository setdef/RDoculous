# frozen_string_literal: true

module RDoculous
  module Lineup
    class LatestAlone < TrunkAndReleases
      def listing = LatestVersion
    end
  end
end
