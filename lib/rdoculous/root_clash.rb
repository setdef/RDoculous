# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later
#++

module RDoculous
  module RootClash
    MESSAGES = {
      %w[latest trunk] => "root trunk puts trunk's docs at the site's root, and versions latest leaves trunk out of the site; write root latest to put the latest release's docs there",
      %w[trunk latest] => "root latest puts the latest release's docs at the site's root, and versions trunk leaves every release out of the site; write root trunk to put trunk's docs there",
    }.freeze

    def self.faults(document) = pairs(Setting.by_name(document)).filter_map { |versions, root| fault(root, versions) }

    def self.pairs(named) = named.fetch("versions", []).product(named.fetch("root", []))

    def self.fault(root, versions) = MESSAGES[[versions.string, root.string]]&.then { Fault.at(root, it) }
  end
end
