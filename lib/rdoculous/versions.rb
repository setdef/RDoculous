# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later
#++

module RDoculous
  class Versions < Data.define(:trunk, :releases, :latest_folder)
    def self.of(checkout:, sources:, settings:) = settings.releases.listing.new(trunk: trunk(checkout, sources, settings), releases: releases(checkout, sources, settings), latest_folder: settings.root.latest_folder)

    def self.trunk(checkout, sources, settings) = Trunk.new(revision: checkout.head, sources:, folder: settings.root.trunk_folder)

    def self.releases(checkout, sources, settings) = checkout.releases(sources, ReleasePlaces.new(selection: settings.releases.selection, latest_folder: settings.root.latest_folder))

    private_class_method :trunk, :releases

    def to_a = [trunk, *releases.to_a]

    def latest = releases.latest || trunk

    def at_root? = to_a.any? { it.folder.root? } || latest_folder.root?

    def left_out = releases.left_out
  end
end
