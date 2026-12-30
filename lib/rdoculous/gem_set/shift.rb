# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later
#++

module RDoculous
  class GemSet
    class Shift
      def initialize(size)
        @size = size
        @working = {}
        @done = Queue.new
      end

      def room? = @working.size < @size

      def busy? = @working.any?

      def start(task)
        worker = @working[task] = task.start
        Thread.new { @done << [task, worker.wait] }
      end

      def next_done = @done.pop.tap { |task, _status| @working.delete(task) }

      def dismiss = @working.each_value(&:stop).each_value(&:wait)
    end
  end
end
