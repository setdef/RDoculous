# frozen_string_literal: true

require "strscan"

module RDoculous
  class Blobs
    def initialize(output) = @scanner = StringScanner.new(output)

    def to_a
      blobs = [] #: Array[String]
      blobs << next_blob until @scanner.eos?
      blobs
    end

    private def next_blob
      @scanner.skip_until(/ (\d+)\n/)
      size = @scanner[1].to_i
      blob = @scanner.peek(size)
      @scanner.pos += size + 1
      blob
    end
  end
end
