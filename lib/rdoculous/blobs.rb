# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later
#++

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
      @scanner.skip_until(/ (?<size>\d+)\n/)
      size = @scanner[:size].to_i
      blob = @scanner.peek(size)
      @scanner.pos += size + 1
      blob
    end
  end
end
