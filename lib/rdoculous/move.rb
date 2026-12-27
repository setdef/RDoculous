# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later
#++

module RDoculous
  class Move < Data.define(:from, :into)
    def run = names.each { place(it) }

    private def names = Dir.glob("**/*", File::FNM_DOTMATCH, base: from)

    private def place(name) = into.beneath(name).take(Pathname(from) + name)
  end
end
