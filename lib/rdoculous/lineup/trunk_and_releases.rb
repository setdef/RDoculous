# frozen_string_literal: true

module RDoculous
  module Lineup
    class TrunkAndReleases < Data.define(:series)
      def selection(oldest) = Selection.new(series:, oldest:)
    end
  end
end
