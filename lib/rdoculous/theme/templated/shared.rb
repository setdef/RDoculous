# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later
#++

module RDoculous
  class Theme
    class Templated
      class Shared < Data.define(:files)
        FOLDER = SiteFolder.new(["theme"])

        def self.paths(files, place) = files.map { place.join(FOLDER.copy_of(it)) }

        def folder = FOLDER

        def write(site)
          place = folder.in(site)
          FileUtils.mkdir_p(place)
          FileUtils.cp_r(files, place)
        end
      end
    end
  end
end
