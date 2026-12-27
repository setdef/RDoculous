# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later
#++

module RDoculous
  class Releases
    def initialize(tags, places:, &release)
      @places = places.of(tags.holding_folder)
      @chosen = places.of(tags.names).keys
      @release = release
    end

    def to_a = @to_a ||= @places.map { |tag, folder| @release.call(tag, folder) }

    def latest = to_a.find { !it.prerelease? }

    def left_out = (@chosen - @places.keys).map(&:label)
  end
end
