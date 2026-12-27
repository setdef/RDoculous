# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: MIT-0
#++

module RDoculous
  class RDocLink < Data.define(:link, :store)
    # RDoc::Markup::ToHtml#gen_url sends a link to one of these to a page named
    # after the file.
    PAGE = /\.(?:rb|rdoc|md)\z/i

    # It writes an image for one of these. A host's address of an image is a page
    # about it.
    IMAGE = /\.(?:gif|png|jpg|jpeg|bmp)\z/

    def url = led || link.url

    private def led = store.linked_page(link) || hosted || unpaged

    private def hosted = (store.hosted(as_read) unless IMAGE.match?(link.url))

    private def as_read = LinkScheme.read(link)

    # RDoc leaves the path of a link: URL as it is.
    private def unpaged = ("link:#{link.from_root}" if PAGE.match?(link.in_version.to_s))
  end
end
