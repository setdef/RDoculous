# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: MIT-0
#++

module RDoculous
  class MergeLine < Data.define(:merge, :labels)
    def self.gather(lines) = lines.group_by(&:merge).map { |merge, same| new(merge:, labels: same.flat_map(&:labels)) }

    def heading = merge.heading

    def order = merge.order

    def to_s = "#{merge}, in #{EnglishList.new(items: labels)}"
  end
end
