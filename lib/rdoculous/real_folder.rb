# frozen_string_literal: true

module RDoculous
  class RealFolder < Data.define(:path)
    def self.of(folder) = new(path: LongPath.of(File.realpath(folder)))

    def holds?(file) = file.start_with?(prefix)

    def relative(file) = file.delete_prefix(prefix)

    private def prefix = File.join(path, "")
  end
end
