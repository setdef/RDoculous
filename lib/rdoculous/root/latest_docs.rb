# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later
#++

module RDoculous
  module Root
    class LatestDocs < Data.define
      def trunk_folder = Trunk::FOLDER

      def front_pages = []

      def latest_folder = SiteFolder::ROOT
    end
  end
end
