# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later
#++

module RDoculous
  class Ancestry < Data.define(:top, :folder)
    def with_settings = all.select { root?(it) }.map(&:to_s)

    private def all = folder.ascend.take_while { it.to_s.start_with?(top) }

    private def root?(folder) = folder.to_s == top || SettingsFile.in_folder?(folder)
  end
end
