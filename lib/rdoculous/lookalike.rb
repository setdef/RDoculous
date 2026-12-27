# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: MIT-0
#++

module RDoculous
  class Lookalike < Data.define(:link, :text)
    def page = link.page

    def in(folder) = with(link: link.in(folder))

    # Its href isn't an address, so a scheme or a slash there means nothing.
    def leads_within?(pages) = link.found_in?(pages)

    def to_s = "#{page}: #{text}"
  end
end
