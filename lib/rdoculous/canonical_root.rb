# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later
#++

require "uri"

module RDoculous
  class CanonicalRoot < Data.define(:url)
    NAME = "canonical-root"

    def self.of(url) = NoCanonicalRoot::NONE.or(url)

    def self.faults(document) = settings(document).reject { address?(it.string) }.map { fault(it) }

    def self.settings(document) = Setting.by_name(document).fetch(NAME, [])

    def self.fault(setting) = Fault.at(setting, "#{NAME} takes the http or https address of a folder, such as https://example.com/docs/, and #{setting.string.inspect} isn't one")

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

    def or(_url) = self

    def address(folder, page) = File.join(url, folder.join(PercentEscapes.write(page)))
  end
end
