# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later
#++

module RDoculous
  class PathCall < Data.define(:pattern, :text, :place)
    def self.from(strings, place:) = new(pattern: strings.fetch(0), text: strings.fetch(1), place:)

    def under(folders) = with(pattern: File.join(*folders, pattern))

    def apply(anchor) = Glob.match?(pattern, anchor.path) ? anchor.call(text) : anchor
  end
end
