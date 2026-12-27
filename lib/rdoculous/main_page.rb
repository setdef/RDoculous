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

    def arguments(paths) = file(paths)&.then { ["--main", it] }.to_a

    def selects?(path) = names.include?(path)

    private def file(paths) = [*names, *READMES].find { paths.include?(it) }
  end
end
