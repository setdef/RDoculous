# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later
#++

module RDoculous
  class Build
    class OfAProject < Data.define(:project, :order)
      def run
        site.build
        conclude("wrote the site to #{order.output}")
      end

      private def conclude(message)
        console.say(message)
        console.finish
      end

      private def site = Site.new(project:, output: order.output_folder, console:)

      private def console = order.console
    end
  end
end
