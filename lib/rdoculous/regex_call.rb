# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later
#++

module RDoculous
  class RegexCall < Data.define(:pattern, :replacement, :place)
    def self.from(strings, place:) = new(pattern: Regexp.new(strings.fetch(0)), replacement: strings.fetch(1), place:)

    def self.fault(setting) = setting.string.then { |source| Fault.at(setting, "call takes a regular expression after (#{Call::REGEX}), and #{source} isn't one") unless compiles?(source) }

    def self.compiles?(source)
      Regexp.new(source)
    rescue RegexpError
      nil
    end

    def under(_folders) = self

    def apply(anchor) = anchor.rewrite(pattern, replacement)
  end
end
