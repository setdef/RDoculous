# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later
#++

module RDoculous
  class GemSet
    class Search < Data.define(:checkout)
      def nearest = checkout.above.filter_map { from(it) }.find(&:covers?)

      private def from(holder) = Above.at(holder, Way.new(top: holder.root, folder: checkout.root))
    end
  end
end
