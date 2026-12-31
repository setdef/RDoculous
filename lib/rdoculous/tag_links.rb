# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: MIT-0
#++

module RDoculous
  class TagLinks < Data.define(:page, :surroundings, :publishable)
    def of(tag) = links(tag) + images(tag) + media(tag)

    private def links(tag) = [tag.href].compact.map { withheld(it) || Link.new(page:, href: it) }

    private def images(tag) = tag.images.map { unpublished(it) || Image.new(page:, href: it) }

    private def media(tag) = tag.media.filter_map { unpublished(it) }

    private def unpublished(href) = withheld(href) || outside(href)

    private def withheld(href) = (WithheldLink.new(page:, href:) if leading_to(href).in_version&.then { publishable.withholds?(it) })

    private def outside(href) = (OutsideImage.new(page:, href:) if surroundings.around?(leading_to(href)))

    private def leading_to(url) = FileLink.new(url:, page:)
  end
end
