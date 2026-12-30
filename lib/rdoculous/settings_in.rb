# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later
#++

module RDoculous
  class SettingsIn < Data.define(:document, :rank)
    def initialize(document:, rank: 0) = super

    def by_name = document.nodes.map { Setting.new(it, rank:) }.group_by(&:name)

    def named(*names) = by_name.slice(*names).values.flatten
  end
end
