# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later
#++

module RDoculous
  class Patience < Data.define(:pauses, :clock)
    class Spent < StandardError; end

    # A virus scanner has a file open for a moment, so the first pauses are short.
    # A web server can keep one until someone stops it, so their sum isn't long.
    TEN_SECONDS = new(pauses: [0.01, 0.02, 0.04, 0.08, 0.15, *([0.2] * 48), 0.1], clock: Kernel)

    def self.on(windows:)
      # Only Windows refuses to move an open file, or to put another in its place.
      { true => TEN_SECONDS, false => NoPatience::NONE }.fetch(windows)
    end

    def outlast(error)
      left = pauses.each
      begin
        yield
      rescue error
        pause(left)
        retry
      end
    end

    def shared
      # Without a block, an enumerator's #each gives the enumerator itself, so
      # every #outlast goes on with the pauses that are left.
      with(pauses: pauses.each)
    end

    private def pause(left)
      clock.sleep(left.next)
    rescue StopIteration
      raise Spent
    end

    HERE = on(windows: Gem.win_platform?)
  end
end
