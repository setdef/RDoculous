# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later
#++

module RDoculous
  class GemSet
    class Outcomes < Data.define(:all)
      def complete? = all.all?(&:built?)

      def any? = all.any?(&:built?)

      def complaints = Verdict.new(all:).complaints

      def entries(output) = all.flat_map { it.entries(output) }

      def clear = all.each(&:clear)

      def end_report(console)
        all.each { it.count(console) }
        console.finish
        Error.stop(complaints)
      end
    end
  end
end
