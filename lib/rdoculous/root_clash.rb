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

    def self.faults(layers) = messages(layers).map { Fault.at(layers.named("root").fetch(0), it) }

    def self.messages(layers) = MESSAGES.slice([layers.string("versions"), layers.string("root")]).values
  end
end
