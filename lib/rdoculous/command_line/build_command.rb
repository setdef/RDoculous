# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later
#++

module RDoculous
  class CommandLine
    class BuildCommand < Data.define(:request, :folder, :streams)
      def run
        build(streams.console)
        0
      rescue Interrupt
        streams.err.puts "rdoculous: build stopped"
        STOPPED
      end

      private def build(console) = Build.new(request:, folder:, console:).run
    end
  end
end
