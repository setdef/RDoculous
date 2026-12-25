# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later
#++

require "delegate"

module RDoculous
  class AddressedPage < SimpleDelegator
    attr_reader :canonical_url

    def self.of(page, look) = new(page, look.address(page.path))

    def initialize(page, canonical_url)
      super(page)
      @canonical_url = canonical_url
    end

    def with_under_title(html) = AddressedPage.new(super, canonical_url)
  end
end
