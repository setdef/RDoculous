# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later
#++

module RDoculous
  class OutputPath
    class Refusal < Data.define(:path, :reason)
      # Windows gives this for a file that another program has open.
      TAKEN = Errno::EACCES

      ADVICE = "If another program has the file open, such as a web server, close the program, and build again."

      def self.of_a_taken_file(path) = Error.new("#{new(path:, reason: TAKEN.new(nil)).message}. #{ADVICE}")

      def error = Error.new(message)

      def message = "#{path}: couldn't put the site in place: #{reason_alone}"

      private def reason_alone
        # The reason's message can also have paths in the hidden folder, which
        # the build deletes.
        SystemCallError.new(nil, reason.errno).message
      end
    end
  end
end
