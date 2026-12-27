# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later
#++

module RDoculous
  class RDocOptions
    class Refusal < Data.define(:said)
      # RDoc puts before it the folder where RDoculous has it read the file.
      OF_THE_FILE = /#{Regexp.escape(PATH)} is .*/

      def self.guard
        yield
      rescue => error
        raise new(said: error.message).error
      end

      def error = Error.new("RDoc can't read #{PATH}: #{reason}")

      private def reason = said[OF_THE_FILE] || said
    end
  end
end
