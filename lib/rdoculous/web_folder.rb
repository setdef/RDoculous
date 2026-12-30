# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later
#++

require "uri"

module RDoculous
  module WebFolder
    def self.address?(text)
      folder?(URI.parse(text))
    rescue URI::Error
      false
    end

    def self.folder?(uri)
      # A page's path goes after the root, so it would become part of a query or
      # a fragment.
      web?(uri) && !uri.query && !uri.fragment
    end

    def self.web?(uri) = uri.is_a?(URI::HTTP) && !uri.host.to_s.empty?
  end
end
