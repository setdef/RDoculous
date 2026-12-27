# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later
#++

module RDoculous
  class MainPage < Data.define(:names)
    READMES = %w[README.md README.markdown README.rdoc README.txt README].freeze

    DEFAULT = new(names: [])

    def or(*others) = with(names: names + others.compact)

    def arguments(paths) = opener(paths)&.then { ["--main", it] }.to_a

    def opening(paths, from:) = paths | [opener(paths, from:)].compact

    def opener(paths, from: paths) = [*(names & from), *(READMES & paths), *(READMES & from)].first
  end
end
