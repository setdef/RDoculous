# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later
#++

module RDoculous
  class Stem < Data.define(:pattern)
    FIXED = /\A[^*?\[{\\]+/

    FOLDERS = %r(\A[^*?\[{\\]*/)

    def names = (pattern[FIXED] || pattern).split("/")

    def folders = pattern[FOLDERS].to_s.split("/")
  end
end
