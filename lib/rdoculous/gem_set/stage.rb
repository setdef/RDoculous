# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later
#++

module RDoculous
  class GemSet
    class Stage < Data.define(:set, :order)
      def fill(folder) = checked(work(folder)).tap { extras(it).write(folder) }

      private def extras(outcomes) = Extras.new(set:, entries: outcomes.entries(order.output))

      private def work(folder) = order.workshop.build(jobs(folder)).tap(&:clear)

      private def jobs(folder) = set.members.jobs(folder, origin)

      private def origin = order.origin(set.root)

      private def checked(outcomes) = order.enough?(outcomes) ? outcomes : refuse(outcomes)

      private def refuse(outcomes) = raise(Error, [*outcomes.complaints, "left #{order.output} as it was"].join("\n"))
    end
  end
end
