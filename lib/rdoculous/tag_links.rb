# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: MIT-0
#++

module RDoculous
  class TagLinks < Data.define(:page, :surroundings)
    def of(tag) = link(tag.href) + images(tag.shown)

    private def link(href) = href ? [Link.new(page:, href:)] : []

    private def images(urls) = urls.select { outside?(it) }.map { OutsideImage.new(page:, href: it) }

    private def outside?(url) = surroundings.around?(FileLink.new(url:, page:))
  end
end
