# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: MIT-0
#++

module RDoculous
  class TagLinks < Data.define(:page, :surroundings, :publishable)
    def of(tag) = links([tag.href].compact) + images(tag.shown)

    private def links(hrefs) = hrefs.map { withheld(it) || Link.new(page:, href: it) }

    private def images(urls) = urls.filter_map { withheld(it) || outside(it) }

    private def withheld(href) = (WithheldLink.new(page:, href:) if leading_to(href).in_version&.then { publishable.withholds?(it) })

    private def outside(href) = (OutsideImage.new(page:, href:) if surroundings.around?(leading_to(href)))

    private def leading_to(url) = FileLink.new(url:, page:)
  end
end
