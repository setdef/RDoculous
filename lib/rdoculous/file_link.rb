# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: MIT-0
#++

module RDoculous
  class FileLink < Data.define(:url, :page)
    def in_version = (target unless elsewhere? || outside?)

    def out_of_root = (target if outside? && !elsewhere?)

    def from_root = address.from_root

    def with_rest(path) = at(from_page(path))

    def at(address) = UrlPath.new(url).replaced(address)

    private def from_page(path) = RelativeUrl.between(page, path)

    private def outside? = Url::OUTSIDE.match?(target)

    private def elsewhere? = address.elsewhere? || url.start_with?("#")

    private def target = address.target

    private def address = Url.new(text: url, page:)
  end
end
