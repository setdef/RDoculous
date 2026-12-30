# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later
#++

module RDoculous
  class CommandLine
    class NoCommand < Data.define(:request, :folder, :streams)
      def run = request.version? ? streams.say("rdoculous #{VERSION}") : usage

      private def usage
        streams.err.puts(Help.overview(long: false))
        2
      end
    end
  end
end
