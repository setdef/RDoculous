# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: MIT-0
#++

module RDoculous
  class GitHubMarkdown
    class Enclosure
      module Rulebook
        BLOCK = Rules.new

        LOOSE = [*Names::FORMATTING, *Names::INLINE, "div"].freeze

        SPECIAL = {
          "h1" => Rules.new(replaces: %w[h1]),
          "li" => Rules.new(walls: [*BLOCK.walls, "ol", "ul"], passes: LOOSE, replaces: %w[li]),
          "dd" => Rules.new(passes: LOOSE, replaces: %w[dd dt]),
          "dt" => Rules.new(passes: LOOSE, replaces: %w[dd dt]),
          "table" => Rules.new(walls: Array.new, passes: [*LOOSE, *Names::BLOCKS, *Names::ROWS], replaces: %w[table]),
        }.freeze

        SHARED = {
          Names::FORMATTING => Rules.new(spares: [*Names::FORMATTING, *Names::BLOCKS]),
          Names::INLINE => Rules.new(walls: [*BLOCK.walls, *Names::BLOCKS, *Names::ROWS]),
          [*Names::ROWS, *Names::CELLS] => Rules.new(walls: %w[table], needs: %w[table]),
        }.flat_map { |names, rules| names.product([rules]) }.to_h.freeze

        def self.of(name) = SPECIAL[name] || SHARED.fetch(name, BLOCK)
      end
    end
  end
end
