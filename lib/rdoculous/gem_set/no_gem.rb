# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later
#++

module RDoculous
  class GemSet
    module NoGem
      def self.broken_by(folders) = folders.empty? ? ["gems covers no folder that is a gem, so there is nothing to build"] : []
    end
  end
end
