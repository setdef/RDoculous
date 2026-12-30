# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later
#++

module RDoculous
  class GemSet
    class Folders < Data.define(:root, :patterns)
      def gems = found.select(&:gem?).map(&:path)

      def announce(console) = found.reject(&:gem?).each { console.say "leaving out #{it}" }

      private def found = paths.map { Folder.new(root:, path: it) }.select(&:exist?)

      private def paths = matches.uniq.sort

      private def matches = patterns.flat_map { it.in(root) }
    end
  end
end
