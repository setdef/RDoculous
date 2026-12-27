# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: MIT-0
#++

module RDoculous
  class Merge < Data.define(:names)
    CAUSE = "this disk ignores case, so each of these pairs of"

    REMEDY = "A build on Linux, as in CI, gives a site that works everywhere:"

    def order = [rank, names]
  end
end
