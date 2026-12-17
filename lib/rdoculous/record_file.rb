# frozen_string_literal: true

require "fileutils"

module RDoculous
  class RecordFile
    # Each key and each value ends with a NUL, the one byte no path can hold.
    TERMINATOR = "\0"

    def self.encoded(map) = map.flatten.map { it + TERMINATOR }.join

    def self.decoded(bytes) = bytes.scan(/([^\0]*)\0([^\0]*)\0/).to_h

    def initialize(path) = @path = path

    def read = guarded { File.exist?(@path) ? whole(File.binread(@path)) : {} }

    def write(map) = guarded do
      FileUtils.mkdir_p(File.dirname(@path))
      replace_with(RecordFile.encoded(map))
    end

    # Renamed into place, never written over, so that a build that reads the
    # file while another writes it, or after another stopped writing it, reads
    # one whole map. The new file is named for the process, so two builds at
    # once never write the same file.
    private def replace_with(bytes)
      fresh = "#{@path}.#{Process.pid}"
      File.binwrite(fresh, bytes)
      File.rename(fresh, @path)
    ensure
      FileUtils.rm_f(fresh)
    end

    # Refused unless .encoded wrote all of it, since reading the entries of
    # part of a record would rest on a guess at how the rest was lost.
    private def whole(bytes)
      map = RecordFile.decoded(bytes)
      raise Error, "#{@path}: cut short, or not a record that RDoculous wrote; delete it, and the next build starts an empty record" unless RecordFile.encoded(map) == bytes

      map
    end

    private def guarded
      yield
    rescue SystemCallError => error
      raise Error, "#{@path}: #{error.message}"
    end
  end
end
