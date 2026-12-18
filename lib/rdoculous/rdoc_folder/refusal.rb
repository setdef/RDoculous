# frozen_string_literal: true

module RDoculous
  class RDocFolder
    class Refusal < Data.define(:said)
      def error = Error.new("#{reason}. Name another folder with --output.")

      # The rest of what RDoc says gives RDoc's option, --op, in place of
      # RDoculous's.
      private def reason = said.lstrip.partition("\n").first.delete_suffix(".")
    end
  end
end
