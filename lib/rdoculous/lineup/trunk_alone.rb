# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later
#++

module RDoculous
  module Lineup
    class TrunkAlone
      def selection(_tags, _oldest) = NoSelection::NONE

      def listing = Versions
    end
  end
end
