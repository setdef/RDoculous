# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: MIT-0
#++

module RDoculous
  class FileLink < Data.define(:url, :page)
    # RDoc::Markup::ToHtml#gen_url sends a link to one of these to a page named
    # after the file.
    PAGE = /\.(?:rb|rdoc|md)\z/i

    REST = /[?#].*/m

    def in_version = (target unless elsewhere? || Url::OUTSIDE.match?(target))

    def with_rest(path) = "#{from_page(path)}#{url[REST]}"

    def unpaged
      # RDoc leaves the path of a link: URL as it is.
      ("link:#{address.from_root}" if in_version && PAGE.match?(target))
    end

    private def from_page(path) = RelativeUrl.between(page, path)

    private def elsewhere? = address.elsewhere? || url.start_with?("#")

    private def target = address.target

    private def address = Url.new(text: url, page:)
  end
end
