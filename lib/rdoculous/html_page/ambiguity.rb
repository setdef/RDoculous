# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: MIT-0
#++

module RDoculous
  module HtmlPage
    class Ambiguity < Error
      # selma has no error class for lol-html's ParsingAmbiguity, and raises a
      # RuntimeError.
      SIGNAL = /\AParsingAmbiguity\(/

      def self.guard(origin, &) = tolerate(-> (reason) { raise new("#{origin} has HTML that a browser could read in more than one way, so RDoculous can't read it: #{reason}") }, &)

      def self.tolerate(otherwise)
        yield
      rescue RuntimeError => error
        reason = error.message
        raise unless SIGNAL.match?(reason)

        otherwise.call(reason)
      end
    end
  end
end
