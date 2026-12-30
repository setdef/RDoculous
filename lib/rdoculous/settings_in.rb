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

    def anywhere(name) = by_name.flat_map { |other, settings| (other == name) ? settings : settings.flat_map { inside(it).anywhere(name) } }

    private def inside(setting) = with(document: setting)
  end
end
