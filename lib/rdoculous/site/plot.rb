# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later
#++

module RDoculous
  class Site
    class Plot < Data.define(:folder)
      TAKEN = "the docs at the site's root have %<path>s, the path of the site's %<path>s/ folder"

      def place(part)
        refuse_taken(part.folder)
        part.write(folder)
      end

      private def refuse_taken(place) = (raise Error, format(TAKEN, path: place.path) if place.occupied?(folder))
    end
  end
end
