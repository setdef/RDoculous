# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: MIT-0
#++

module RDoculous
  module Unplaced
    def self.listing?(_path) = false
  end

  module Placement
    def place(part) = @part = part

    def listing?(path) = part.listing?(path)

    def listing_for?(file) = listing?(file.relative_name)

    private def part = @part || Unplaced
  end

  module PlacedStore
    def linked_page(link) = link.in_version&.then { page_path(it) }&.then { link.with_rest(it) }

    def page_path(file) = FilePage.new(file:, store: self).path
  end
end
