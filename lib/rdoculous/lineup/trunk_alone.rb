# frozen_string_literal: true

module RDoculous
  module Lineup
    class TrunkAlone
      def selection(_oldest) = NoSelection::NONE

      def listing = Versions
    end
  end
end
