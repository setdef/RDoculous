# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later
#++

module RDoculous
  class Site
    class BesideVersions < Data.define(:project, :look)
      def to_a = [*latest, *project.front_pages(look), *look.shared_parts]

      private def latest = look.switcher.listed_latest.flat_map { copies_of(it) }

      private def copies_of(version) = LatestFolder.parts(version, look:, folder: project.latest_folder)
    end
  end
end
