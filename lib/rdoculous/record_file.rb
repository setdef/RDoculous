# frozen_string_literal: true

require "fileutils"

module RDoculous
  class RecordFile
    # Each key and each value ends with a NUL, the one byte no path can hold.
    TERMINATOR = "\0"

    def self.encoded(map) = map.flatten.map { it + TERMINATOR }.join

    def self.decoded(bytes) = bytes.split(TERMINATOR).each_slice(2).to_h

    def initialize(path) = @path = path

    def read = guarded { File.exist?(@path) ? RecordFile.decoded(File.binread(@path)) : {} }

    def write(map) = guarded do
      FileUtils.mkdir_p(File.dirname(@path))
      File.binwrite(@path, RecordFile.encoded(map))
    end

    private def guarded
      yield
    rescue SystemCallError => error
      raise Error, "#{@path}: #{error.message}"
    end
  end
end
