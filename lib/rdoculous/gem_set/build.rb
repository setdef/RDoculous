# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later
#++

module RDoculous
  class GemSet
    class Build < Data.define(:set, :order)
      def run = conclude(publish(announced.checked))

      private def announced = set.tap { Announcement.new(folders: it.folders).to(console) }

      private def publish(set) = order.output_folder.write { Stage.new(set:, order:).fill(it) }

      private def conclude(outcomes)
        console.say "wrote the sites and their list to #{order.output}"
        outcomes.end_report(console)
      end

      private def console = order.console
    end
  end
end
