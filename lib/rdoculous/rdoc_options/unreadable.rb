# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later
#++

module RDoculous
  class RDocOptions
    class Unreadable < RDocOptions
      def initialize(error)
        super("")
        @error = error
      end

      def left_out = ["leaving out RDoc's options, since #{@error.message}"]
    end
  end
end
