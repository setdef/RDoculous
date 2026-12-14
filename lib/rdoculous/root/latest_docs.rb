# frozen_string_literal: true

module RDoculous
  module Root
    class LatestDocs < Data.define
      def trunk_folder = Trunk::FOLDER

      def front_pages = []

      def latest_folder = SiteFolder::ROOT
    end
  end
end
