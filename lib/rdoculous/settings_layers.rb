# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later
#++

module RDoculous
  class SettingsLayers < Data.define(:all)
    def above(layer) = with(all: [*all, layer])

    def named(name) = all.each_with_index.flat_map { |layer, rank| layer.all(name, rank) }

    def string(name) = named(name).first&.string

    def patterns(name) = PathPattern.all(named(name))

    def file(name) = giver(name)&.given_file(name)

    def giver(name) = all.find { it.all(name, 0).any? }
  end
end
