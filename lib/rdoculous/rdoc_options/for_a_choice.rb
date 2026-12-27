# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later
#++

require "delegate"

module RDoculous
  class RDocOptions
    class ForAChoice < SimpleDelegator
      def exclude = super&.then { Exclusion.new(pattern: it, folder: root.to_s) }
    end
  end
end
