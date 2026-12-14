# frozen_string_literal: true

module RDoculous
  module Root
    class FrontPage < Data.define
      def trunk_folder = Trunk::FOLDER

      def front_pages = [yield]
    end
  end
end
