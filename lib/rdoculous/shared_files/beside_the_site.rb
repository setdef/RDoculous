# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later
#++

module RDoculous
  module SharedFiles
    module BesideTheSite
      # Sites that different releases built can be beside each other, and each
      # keeps the files that its pages were made for.
      NAME = "rdoculous-#{VERSION}".freeze

      # The folder, from the root of the site of all of them.
      FOLDER = SiteFolder.new([NAME])

      def self.folder = SiteFolder.new(["..", NAME])

      def self.parts(_theme) = []
    end
  end
end
