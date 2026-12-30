# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later
#++

module RDoculous
  class GemSet
    class ListFiles < Data.define(:set)
      def folder = List::FOLDER

      def write(site)
        place = folder.in(site)
        place.mkpath
        parts.each { it.write(place.to_s) }
      end

      private def parts = [Libraries.new, *of_themes, own]

      private def of_themes = set.members.themes.flat_map(&:beside_versions)

      private def own = OwnFiles.new(theme: set.outside.theme)
    end
  end
end
