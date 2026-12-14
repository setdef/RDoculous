# frozen_string_literal: true

module RDoculous
  class SectionSetting
    class Around < Data.define(:mode, :folders)
      TOP = new(mode: nil, folders: [])

      def pattern(path) = PathPattern.new(text: File.join(*folders, path))
    end
  end
end
