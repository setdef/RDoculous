# frozen_string_literal: true

module RDoculous
  class Theme
    class Templated
      class Signature < Data.define(:name, :call, :result)
        ARROW = /\s+(?:->|=>|→)\s+/

        RECEIVER = /\A\w+\./

        def self.of(name, line)
          call, arrow, result = line.strip.sub(RECEIVER, "").rpartition(ARROW)
          arrow.empty? ? new(name:, call: result, result: nil) : new(name:, call:, result:)
        end

        def named? = call.start_with?(name)

        def arguments = call.delete_prefix(name)
      end
    end
  end
end
