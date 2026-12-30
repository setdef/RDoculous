# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later
#++

module RDoculous
  class Request
    class Jobs < Data.define(:text)
      def to_i = text.match?(/\A0*[1-9]\d*\z/) ? text.to_i : raise(Mistake, "--jobs takes a whole number, 1 or higher, and #{text.inspect} isn't one")
    end
  end
end
