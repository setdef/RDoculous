# frozen_string_literal: true

module RDoculous
  module HtmlPage
    class Ambiguity < Error
      # selma gives lol-html's ParsingAmbiguity as a RuntimeError whose message
      # is the error's Debug text. It has no error class to match.
      SIGNAL = /\AParsingAmbiguity\(/

      def self.guard(origin)
        yield
      rescue RuntimeError => error
        reason = error.message
        raise unless SIGNAL.match?(reason)

        raise new("#{origin} has HTML that a browser could read in more than one way, so RDoculous can't read it: #{reason}")
      end
    end
  end
end
