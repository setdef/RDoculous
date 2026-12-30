# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later
#++

require "tmpdir"

module RDoculous
  class GemSet
    class Workshop < Data.define(:size, :console)
      def build(jobs) = Dir.mktmpdir { finish(Task.all(jobs, it)) }

      private def finish(tasks)
        progress = Progress.new(tasks, console:)
        Crew.new(size, progress).work_through(tasks)
        progress.outcomes
      end
    end
  end
end
