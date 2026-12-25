# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: MIT-0
#++

module RDoculous
  module MarkdownFiles
    class Headings < Data.define(:blocks)
      HIGHEST = 1

      LEVELS = (HIGHEST..6)

      # The blocks that can have a heading inside.
      HOLDERS = %i[block_quote list].freeze

      def self.opened(block) = HOLDERS.include?(block.type) ? block.walk.to_a : [block]

      def move(levels) = all.each { it.header_level = (it.header_level + levels).clamp(LEVELS) }

      def top = move(HIGHEST - highest)

      private def highest = all.map(&:header_level).min.to_i

      private def all = blocks.flat_map { Headings.opened(it) }.select { it.type == :heading }
    end
  end
end
