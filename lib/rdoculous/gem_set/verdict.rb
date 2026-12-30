# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later
#++

module RDoculous
  class GemSet
    class Verdict < Data.define(:all)
      def complaints = all.all?(&:built?) ? [] : [*all.flat_map(&:lines), to_s]

      def to_s = "built #{all.count(&:built?)} of #{all.size} gems"
    end
  end
end
