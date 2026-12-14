# frozen_string_literal: true

module RDoculous
  class Site
    class Assembly < Data.define(:folder, :versions, :others)
      TAKEN = "the docs at the site's root have %<path>s, the path of the site's %<path>s/ folder"

      def write = ordered.to_h { [it, place(it)] }.values_at(*versions)

      # The parts at the root come first, so that the root holds only their
      # files when the build looks there for the folder of another part.
      private def ordered = [*versions, *others].partition { it.folder.root? }.flatten

      private def place(part)
        refuse_taken(part.folder)
        part.write(folder)
      end

      # Writing into a folder that exists would mix the two, and a copy into
      # one would nest the copy inside it.
      private def refuse_taken(place) = (raise Error, format(TAKEN, path: place.path) if place.occupied?(folder))
    end
  end
end
