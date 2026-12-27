# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: MIT-0
#++

module RDoculous
  class Link < Data.define(:page, :href)
    def self.ordered(links) = links.group_by(&:page).sort.flat_map(&:last)

    def elsewhere? = url.elsewhere?

    def target = url.target

    def in(folder) = with(page: folder.join(page))

    def leads_within?(pages) = elsewhere? || found_in?(pages)

    def found_in?(pages) = lands?(pages.anchors_at(target), pages)

    def reaches?(anchors) = Fragment.of(href).reaches?(anchors)

    def to_s = "#{page} links to #{href}, which leads nowhere"

    private def lands?(anchors, pages) = anchors ? reaches?(anchors) : pages.file?(target)

    private def url = Url.new(text: href, page:)
  end
end
