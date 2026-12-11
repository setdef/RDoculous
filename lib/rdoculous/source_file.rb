# frozen_string_literal: true

module RDoculous
  class SourceFile < Data.define(:path)
    FOLDER_AND_EXTENSION = %r{\A(?:lib|sig)/|\.rbs?\z}

    def names = constant_path.ascend.map(&:to_s)

    private def constant_path = Pathname(path.gsub(FOLDER_AND_EXTENSION, ""))
  end
end
