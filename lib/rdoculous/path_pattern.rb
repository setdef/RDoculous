# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later
#++

module RDoculous
  class PathPattern < Data.define(:text)
    FIXED = /\A[^*?\[{\\]+/

    FOLDERS = %r(\A[^*?\[{\\]*/)

    def self.all(settings) = settings.flat_map(&:strings).map { new(text: it) }

    def covers?(path) = Pathname(path).ascend.any? { matches?(it) }

    def names?(path) = written.all?(HiddenNames.of(path).names) && HiddenNames.places(path).any? { matches?(it) }

    def base = (text[FIXED] || text).split("/")

    def folders = text[FOLDERS].to_s.split("/")

    private def written = WrittenNames.new(pattern: text)

    private def matches?(path) = Glob.match?(text, path.to_s)
  end
end
