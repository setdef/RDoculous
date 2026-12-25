# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later
#++

module RDoculous
  class MainPage < Data.define(:named)
    READMES = %w[README.md README.markdown README.rdoc README.txt README].freeze

    DEFAULT = new(named: nil)

    def arguments(paths) = file(paths)&.then { ["--main", it] }.to_a

    def selects?(path) = path == named

    private def file(paths) = [named, *READMES].find { paths.include?(it) }
  end
end
