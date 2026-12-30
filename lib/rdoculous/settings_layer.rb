# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later
#++

module RDoculous
  class SettingsLayer < Data.define(:nodes, :head)
    def all(name, rank) = Setting.by_name(self, rank:).fetch(name, [])

    def file(name) = all(name, 0).first&.then { GivenFile.new(path: it.string, head:) }
  end
end
