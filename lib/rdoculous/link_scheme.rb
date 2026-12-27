# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: MIT-0
#++

module RDoculous
  module LinkScheme
    # RDoc reads the path of a URL in this scheme from the root of the version's
    # docs, not from the page.
    PATH = /\Alink:(.*)/i

    def self.read(link) = link.url[PATH, 1]&.then { link.with(url: it, page: Page::MAIN) } || link
  end
end
