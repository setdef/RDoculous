# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later
#++

module RDoculous
  class IndexTemplate
    class Failure < Data.define(:path, :error)
      def message = "#{place}#{error.message}"

      private def place = frame&.then { "#{path}:#{it.lineno}: " }

      private def frame = frames.find { it.path == path }

      private def frames = error.backtrace_locations.to_a
    end
  end
end
