# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later
#++

module RDoculous
  class PathPattern < Data.define(:text)
    def self.all(settings) = settings.flat_map(&:strings).map { new(text: it) }

    def covers?(path) = Pathname(path).ascend.any? { matches?(it) }

    def names?(path) = written.all?(HiddenNames.of(path).names) && HiddenNames.places(path).any? { matches?(it) }

    def stem = Stem.new(pattern: text)

    private def written = WrittenNames.new(pattern: text)

    private def matches?(path) = Glob.match?(text, path.to_s)
  end
end
