# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later
#++

require "tmpdir"

module RDoculous
  class Site
    class Assembly < Data.define(:folder, :versions, :others)
      def write
        # The latest version's docs come before those at the root, and the build
        # can't tell what the root has taken once they are in the site.
        Dir.mktmpdir(".aside-", folder) { |aside| write_all(versions.parts(aside)) }
      end

      private def write_all(docs) = ordered(docs).to_h { [it, plot.place(it)] }.values_at(*docs)

      private def ordered(docs)
        # A part at the root can have a folder where another part goes, so it
        # has to be written before the build looks there.
        [*docs, *others].partition { it.folder.root? }.flatten
      end

      private def plot = Plot.new(folder:)
    end
  end
end
