# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: MIT-0
#++

module RDoculous
  class FileLink < Data.define(:url, :page)
    def in_version = (target unless elsewhere? || Url::OUTSIDE.match?(target))

    def from_root = address.from_root

    def with_rest(path) = UrlPath.new(url).replaced(from_page(path))

    private def from_page(path) = RelativeUrl.between(page, path)

    private def elsewhere? = address.elsewhere? || url.start_with?("#")

    private def target = address.target

    private def address = Url.new(text: url, page:)
  end
end
