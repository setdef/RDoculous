# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: MIT-0
#++

module RDoculous
  class RootUrl < Data.define(:text, :page, :root)
    # Two slashes lead to another host, and one alone leads to no file.
    FROM_ROOT = %r{\A/([^/?#][^?#]*)}

    def relative = from_page&.then { UrlPath.new(text).replaced(it) } || text

    private def from_page = from_project&.then { RelativeUrl.between(page, it) }

    private def from_project = text[FROM_ROOT, 1]&.then { root.from_project(it) }
  end
end
