# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later
#++

module RDoculous
  class Releases
    def initialize(tags, places:, &release)
      @holding = tags.holding_folder
      @omissions = Omissions.new(places.lost(tags.names, @holding))
      @with_docs = WithDocs.new(places:, made: Made.new(&release), omissions: @omissions)
    end

    def to_a = @to_a ||= @with_docs.among(@holding)

    def latest = to_a.find { !it.prerelease? }

    # Which releases have nothing to document is known once each has its place.
    def left_out = to_a.then { @omissions.to_a }
  end
end
