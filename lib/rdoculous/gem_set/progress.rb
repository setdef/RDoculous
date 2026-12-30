# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later
#++

module RDoculous
  class GemSet
    class Progress
      def initialize(tasks, console:)
        @tasks = tasks
        @console = console
        @outcomes = {}
      end

      def outcomes = Outcomes.new(all: @tasks.map { @outcomes.fetch(it) })

      def started(task) = say("building #{task.name}")

      def ended(task, status)
        ending = task.ending(status)
        @outcomes[task] = ending.outcome
        say(*ending.messages, "#{@outcomes[task]}, #{@outcomes.size} of #{@tasks.size}")
      end

      # A build says so before it waits for what is still going on.
      def stopping = say("stopping")

      private def say(*messages) = messages.each { @console.say(it) }
    end
  end
end
