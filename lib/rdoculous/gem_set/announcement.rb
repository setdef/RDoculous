# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later
#++

module RDoculous
  class GemSet
    class Announcement < Data.define(:folders)
      def to(console) = folders.left_out.each { console.say "leaving out #{it}" }
    end
  end
end
