# frozen_string_literal: true

module RDoculous
  class Site
    class Assembly < Data.define(:folder, :versions, :others)
      TAKEN = "the docs at the site's root have %<path>s, the path of the site's %<path>s/ folder"

      def write = ordered.to_h { [it, place(it)] }.values_at(*versions)

      private def ordered
        # A part at the root can have a folder where another part goes, so it
        # has to be written before the build looks there.
        [*versions, *others].partition { it.folder.root? }.flatten
      end

      private def place(part)
        refuse_taken(part.folder)
        part.write(folder)
      end

      private def refuse_taken(place) = (raise Error, format(TAKEN, path: place.path) if place.occupied?(folder))
    end
  end
end
