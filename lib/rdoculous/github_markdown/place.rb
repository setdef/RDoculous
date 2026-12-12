# frozen_string_literal: true

module RDoculous
  class GitHubMarkdown
    class Place < Data.define(:element, :attribute)
      # A value that takes the prefix: one that has it already, as each
      # heading's id does, and the ids that commonmarker writes for
      # footnotes, which its links to them name as written, stay as they are.
      TAKES_PREFIX = /\A(?!#{ID_PREFIX}|fn(?:ref)?-\d)./m

      def prefix = (element[attribute] = "#{ID_PREFIX}#{name}" if prefixable?)

      private def prefixable? = TAKES_PREFIX.match?(name.to_s)

      private def name = element[attribute]
    end
  end
end
