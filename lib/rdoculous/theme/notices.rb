# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later
#++

module RDoculous
  class Theme
    module Notices
      RDOCULOUS = "#{FOLDER}/rdoculous-license.txt"

      ALIKI = "#{FOLDER}/aliki-license.txt"

      ALL = [RDOCULOUS, ALIKI].freeze
    end
  end
end
