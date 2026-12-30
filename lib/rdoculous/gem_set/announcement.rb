# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later
#++

module RDoculous
  class GemSet
    class Announcement < Data.define(:folders)
      # The count is the last thing said before the build reads each gem, which
      # takes longer with each one.
      def to(console) = lines.each { console.say it }

      private def lines = [*folders.left_out.map { "leaving out #{it}" }, "reading the gems, #{folders.gems.size} in all"]
    end
  end
end
