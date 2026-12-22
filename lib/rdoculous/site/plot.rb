# frozen_string_literal: true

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
