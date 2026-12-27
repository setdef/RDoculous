# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later
#++

module RDoculous
  class Git
    class Items < Data.define(:output)
      def to_a = output.split("\0").map { decoded(it) }

      # A path has to equal the same path in RDoc's pages, which are UTF-8. A
      # file's name can be any bytes, though, and Ruby raises when a pattern
      # meets text that is invalid in its encoding.
      private def decoded(item) = item.force_encoding(Encoding::UTF_8).then { it.valid_encoding? ? it : it.b }
    end
  end
end
