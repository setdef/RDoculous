# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later
#++

module RDoculous
  class GemSet
    class Crew
      def initialize(size, progress)
        @shift = Shift.new(size)
        @progress = progress
      end

      def work_through(tasks)
        waiting = tasks.dup
        finish_one while start_some(waiting)
      rescue Interrupt
        @progress.stopping
        raise
      ensure
        @shift.dismiss
      end

      private def start_some(waiting)
        start(waiting.shift) while waiting.any? && @shift.room?
        @shift.busy?
      end

      private def start(task)
        @progress.started(task)
        @shift.start(task)
      end

      private def finish_one = @progress.ended(*@shift.next_done)
    end
  end
end
