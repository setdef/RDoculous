# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later
#++

module RDoculous
  module Root
    class TrunkDocs < Data.define
      def trunk_folder = SiteFolder::ROOT

      def front_pages = []

      def latest_folder = LatestFolder::FOLDER
    end
  end
end
