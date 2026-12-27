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

    def url = store.linked_page(link) || unpaged || link.url

    # RDoc leaves the path of a link: URL as it is.
    private def unpaged = ("link:#{link.from_root}" if PAGE.match?(link.in_version.to_s))
  end
end
