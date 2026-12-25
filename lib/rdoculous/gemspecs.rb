# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later
#++

module RDoculous
  class Gemspecs < Data.define(:version)
    # At the root of the project alone.
    PATTERN = "*.gemspec"

    def summary = sole&.summary

    private def sole = texts.then { Gemspec.new(text: it.fetch(0)) if it.one? }

    private def texts = version.copies(paths).values

    private def paths = version.listed.select { Glob.match?(PATTERN, it) }
  end
end
