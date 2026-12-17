# frozen_string_literal: true

module RDoculous
  class Theme
    class Templated
      class Shared < Data.define(:files)
        FOLDER = SiteFolder.new(["theme"])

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
