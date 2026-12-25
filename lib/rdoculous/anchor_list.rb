# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: MIT-0
#++

module RDoculous
  class AnchorList < Data.define(:headings, :ids)
    def self.of(heading, ids) = new(headings: [heading], ids:)

    def to_a = ids.empty? ? [] : [*headings, *ids]
  end
end
