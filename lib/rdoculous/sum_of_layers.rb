# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later
#++

module RDoculous
  class SumOfLayers < Data.define(:layers)
    # The settings that give the path of a file.
    FILES = %w[style-sheet version-index].freeze

    # Two files can each be right alone, and wrong together.
    def complaints = missing_files + contradictions

    private def missing_files = FILES.flat_map { layers.giver(it)&.lacking(it).to_a }

    private def contradictions = layers.giver("root")&.complaints(faults_of_root).to_a

    private def faults_of_root = RootClash.faults(layers)
  end
end
