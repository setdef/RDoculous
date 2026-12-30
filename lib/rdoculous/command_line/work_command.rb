# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later
#++

module RDoculous
  class CommandLine
    class WorkCommand < Data.define(:request, :folder, :streams)
      def run
        # RDoc prints some of its warnings there, and both streams go to one file.
        $stdout.sync = true
        lifeline.hold { worker.run }
        0
      end

      private def lifeline = GemSet::Lifeline.moved(streams.input, -> { exit!(STOPPED) })

      private def worker = GemSet::Worker.new(folder: GemSet::WorkFolder.new(path: request.folder), log: streams.err)
    end
  end
end
