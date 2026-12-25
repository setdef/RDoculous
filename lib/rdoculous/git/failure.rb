# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later
#++

module RDoculous
  class Git
    class Failure < Data.define(:command, :folder, :said)
      # git ends this message in two ways, and exits with the same status when
      # it refuses a repository.
      OUTSIDE = "not a git repository (or any"

      def error = outside? ? Unavailable.new("no git repository holds it") : Error.new(message)

      private def outside? = said.include?(OUTSIDE)

      private def message = "git #{command} failed in #{folder}: #{said.strip}"
    end
  end
end
