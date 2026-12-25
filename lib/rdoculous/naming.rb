# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later
#++

module RDoculous
  module Naming
    PAGES = Pages.new(calls: Calls::NONE)

    MODES = { "files" => Files }.freeze

    def self.of(mode, calls) = MODES.fetch(mode, Pages).new(calls:)
  end
end
