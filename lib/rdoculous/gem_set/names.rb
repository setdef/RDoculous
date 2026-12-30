# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later
#++

module RDoculous
  class GemSet
    class Names < Data.define(:set)
      RULES = [NoGem, SharedName, TakenName].freeze

      def complaints = set.file.lines(faults)

      private def faults = wrong.map { Fault.at(set.block.setting, it) }

      private def wrong = RULES.flat_map { it.broken_by(by_name) }

      # Some disks ignore case, and a site has the same addresses wherever it is
      # built.
      private def by_name = set.folders.gems.group_by { File.basename(it).downcase(:fold) }
    end
  end
end
