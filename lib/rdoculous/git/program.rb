# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later
#++

require "open3"

module RDoculous
  class Git
    class Program < Data.define(:name, :folder)
      # Failure matches git's messages, which git translates for the user's
      # locale.
      ENVIRONMENT = { "LC_ALL" => "C" }.freeze

      def run(arguments, input)
        output, error, status = capture(arguments, input)
        raise failure(arguments, error) unless status.success?

        output
      end

      private def capture(arguments, input)
        Open3.capture3(ENVIRONMENT, name, "-C", folder, *arguments, stdin_data: input, binmode: true)
      rescue Errno::ENOENT
        raise Unavailable, "#{name} isn't on PATH"
      end

      private def failure(arguments, said) = Failure.new(arguments.first, folder, said).error
    end
  end
end
