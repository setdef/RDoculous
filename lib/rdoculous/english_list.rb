# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: MIT-0
#++

module RDoculous
  class EnglishList < Data.define(:items)
    def to_s = (items.size < 3) ? items.join(" and ") : series

    private def series
      *leading, last = items
      "#{leading.join(', ')}, and #{last}"
    end
  end
end
