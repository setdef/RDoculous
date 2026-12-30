# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later
#++

module RDoculous
  class SumOfLayers < Data.define(:layers)
    # The settings that give the path of a file.
    FILES = %w[style-sheet version-index gem-index].freeze

    # A person hears of every mistake at once, whichever kinds they are.
    def mistakes(wrong_values) = missing_files + wrong_values + contradictions

    private def missing_files = FILES.flat_map { layers.giver(it)&.lacking(it).to_a }

    private def contradictions = layers.giver("root")&.complaints(faults_of_root).to_a

    private def faults_of_root = RootClash.faults(layers)
  end
end
