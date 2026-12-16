# frozen_string_literal: true

module RDoculous
  class Git
    class Failure < Data.define(:command, :folder, :said)
      # git translates its messages for the user's locale unless LC_ALL is C,
      # and says no more than this of a folder outside every repository.
      OUTSIDE = "not a git repository (or any"

      def error = outside? ? Unavailable.new("no git repository holds it") : Error.new(message)

      private def outside? = said.include?(OUTSIDE)

      private def message = "git #{command} failed in #{folder}: #{said.strip}"
    end
  end
end
