# frozen_string_literal: true

module RDoculous
  class SiteListing
    class Entry < Data.define(:path, :stat)
      # Each of the four facts ends with a NUL, the one byte no path can
      # hold, so no two listings run together into one.
      def to_s = facts.map { "#{it}\0".b }.join

      private def facts = [path, stat.ftype, *contents]

      private def contents = stat.file? ? measures : [nil, nil]

      private def measures = [stat.size, stat.mtime.to_r]
    end
  end
end
