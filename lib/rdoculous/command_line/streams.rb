# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later
#++

module RDoculous
  class CommandLine
    class Streams < Data.define(:out, :err, :input)
      def console = Console.new(out:, err:)

      def say(text)
        out.puts(text)
        0
      end
    end
  end
end
