# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later
#++

module RDoculous
  class ReleaseTags
    class Pattern < Data.define(:prefix)
      PLACE = "*"

      def self.readable?(text) = text.end_with?(PLACE) && text.count(PLACE) == 1

      def self.of(text) = new(prefix: text.delete_suffix(PLACE))

      def number(name)
        rest = name.delete_prefix(prefix)
        # RubyGems reads an empty string as the version 0.
        rest if name.start_with?(prefix) && !rest.empty? && Gem::Version.correct?(rest)
      end
    end
  end
end
