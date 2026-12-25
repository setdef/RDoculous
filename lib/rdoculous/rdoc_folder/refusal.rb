# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later
#++

module RDoculous
  class RDocFolder
    class Refusal < Data.define(:said)
      def error = Error.new("#{reason}. Name another folder with --output.")

      private def reason
        # The rest of RDoc's message is about --op, which RDoculous calls
        # --output.
        said.lstrip.partition("\n").first.delete_suffix(".")
      end
    end
  end
end
