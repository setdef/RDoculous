# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later
#++

module RDoculous
  class SectionSetting
    class Group < SectionSetting
      private def folders = around.folders
    end
  end
end
