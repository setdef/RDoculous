# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later
#++

module RDoculous
  class GemSet
    class MemberLayers < Data.define(:set, :own)
      # What is outside the block is checked once, as the set's.
      def conflicts = SumOfLayers.new(layers: written).mistakes([])

      def all = written.above(set.outside.for_every_gem)

      private def written = SettingsLayers.new(all: [own, block])

      private def block = set.block.for_the_files_of(own.head)
    end
  end
end
