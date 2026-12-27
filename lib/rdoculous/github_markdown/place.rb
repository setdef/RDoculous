# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: MIT-0
#++

module RDoculous
  class GitHubMarkdown
    class Place < Data.define(:element, :attribute)
      # commonmarker has prefixed a heading's id already.
      TAKES_PREFIX = /\A(?!#{ID_PREFIX})./m

      def prefix = (element[attribute] = "#{ID_PREFIX}#{name}" if prefixable?)

      def unprefix = element[attribute] = name.to_s.delete_prefix(ID_PREFIX)

      private def prefixable? = TAKES_PREFIX.match?(name.to_s)

      private def name = element[attribute]
    end
  end
end
