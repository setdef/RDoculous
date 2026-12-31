# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later
#++

module RDoculous
  class Unreleased < Data.define(:trunk)
    WITHOUT_DOCS = "%s, which has nothing to document"

    def to_a = docs? ? [trunk] : []

    def left_out = docs? ? [] : [format(WITHOUT_DOCS, trunk.label)]

    private def docs? = trunk.any_docs?
  end
end
