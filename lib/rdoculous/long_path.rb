# frozen_string_literal: true

module RDoculous
  module LongPath
    def self.of(path)
      parent = File.dirname(path)
      return path if parent == path

      # Ruby has no call for Windows' GetLongPathNameW, and File.absolute_path
      # names only a path's last part by its long name, so the path is rebuilt
      # one folder at a time.
      File.absolute_path(File.basename(path), of(parent))
    end
  end
end
