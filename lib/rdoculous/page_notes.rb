# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: MIT-0
#++

module RDoculous
  class PageNotes
    def self.of(part) = new(part.surroundings, part.publishable)

    def initialize(surroundings = Surroundings::NONE, publishable = PublishableFiles::NONE)
      @surroundings = surroundings
      @publishable = publishable
      @pages = {}
    end

    def of(page) = @pages[page] ||= NotedPage.new(TagLinks.new(page:, surroundings: @surroundings, publishable: @publishable))

    def links = @pages.values.flat_map(&:links)

    def lookalikes = @pages.values.flat_map(&:lookalikes)

    def anchors = @pages.transform_values(&:anchors)

    def anchor_all(pages) = tap { pages.each { |page, names| of(page).anchor(*names) } }
  end
end
