# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: MIT-0
#++

module RDoculous
  module PlacedStore
    def destination(link) = linked_page(link) || hosted(link)

    def linked_page(link) = link.in_version&.then { page_path(it) }&.then { link.with_rest(it) }

    def hosted(link) = surroundings.destination(link)

    def page_path(file) = FilePage.new(file:, store: self).path

    def from_page(url, page) = RootUrl.new(text: url, page:, surroundings:).relative

    private def surroundings = options.part.surroundings
  end
end
