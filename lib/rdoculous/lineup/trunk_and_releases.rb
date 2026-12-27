# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later
#++

module RDoculous
  module Lineup
    class TrunkAndReleases < Data.define(:series)
      def selection(tags, oldest) = Selection.new(series:, tags:, oldest:)

      def listing = Versions
    end
  end
end
