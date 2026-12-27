# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later
#++

module RDoculous
  class Site
    class BesideVersions < Data.define(:project, :look)
      def to_a = [*latest, *project.front_pages(look), Libraries.new, *look.beside_versions]

      private def latest = LatestFolder.parts(project.latest, look:, folder: project.latest_folder)
    end
  end
end
