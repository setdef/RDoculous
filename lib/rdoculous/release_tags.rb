# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later
#++

module RDoculous
  class ReleaseTags < Data.define(:patterns)
    def self.of(texts) = new(patterns: texts.map { Pattern.of(it) })

    DEFAULT = of(["v*"])

    def among(names) = names.filter_map { tag(it) }

    private def tag(name) = number(name)&.then { Release::Tag.new(name:, number: it) }

    private def number(name) = patterns.filter_map { it.number(name) }.first
  end
end
