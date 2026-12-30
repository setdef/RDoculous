# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later
#++

module RDoculous
  class GemSet
    class Patterns < Data.define(:all)
      def self.of(texts) = new(all: texts.map { Pattern.new(text: it) })

      def usable? = all.any? && all.all?(&:inside?)

      def cover?(folder) = all.any? { it.cover?(folder) }

      def in(root) = all.flat_map { it.in(root) }.uniq.sort
    end
  end
end
