# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later
#++

module RDoculous
  class Calls < Data.define(:all)
    NONE = new(all: [])

    def self.of(settings) = NONE.inside(settings.map { Call.of(it) })

    def inside(calls) = with(all: [*all, *calls].sort_by(&:place))

    def folder(path) = apply(AnchorText.folder(path)).humanized

    def source(file) = apply(AnchorText.source(file)).humanized

    def apply(anchor) = all.reduce(anchor) { |text, call| call.apply(text) }
  end
end
