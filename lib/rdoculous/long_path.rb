# frozen_string_literal: true

module RDoculous
  module LongPath
    def self.of(path, absolute: File.method(:absolute_path))
      parent = File.dirname(path)
      return path if parent == path

      # On Windows, File.absolute_path gives the long name of a path's last part
      # only.
      absolute.call(File.basename(path), of(parent, absolute:))
    end
  end
end
