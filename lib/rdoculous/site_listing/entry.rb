# frozen_string_literal: true

module RDoculous
  class SiteListing
    class Entry < Data.define(:path, :stat)
      # Each fact ends with a NUL, the one byte no path can hold, so no two
      # listings run together into one.
      def to_s = facts.map { "#{it}\0".b }.join

      private def facts = stat.file? ? [*identity, *measures] : identity

      private def identity = [path, stat.ftype]

      private def measures = [stat.size, stat.mtime.to_r]
    end
  end
end
