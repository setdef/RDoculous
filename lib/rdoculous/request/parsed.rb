# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later
#++

module RDoculous
  class Request
    class Parsed < Data.define(:output)
      def request = Request.new(command: output.cmd.name, values:)

      private def values = given.to_h { |named, value| [named.name, value.to_s] }

      private def given = [*output.flags, *output.args]
    end
  end
end
