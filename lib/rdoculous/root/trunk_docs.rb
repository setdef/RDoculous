# frozen_string_literal: true

module RDoculous
  module Root
    class TrunkDocs < Data.define
      def trunk_folder = SiteFolder::ROOT

      def front_pages = []

      def latest_folder = LatestFolder::FOLDER
    end
  end
end
