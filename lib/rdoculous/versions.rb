# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later
#++

module RDoculous
  class Versions < Data.define(:trunk, :releases, :latest_folder)
    def self.of(checkout:, sources:, settings:)
      choice = settings.releases
      choice.listing.at(choice.places(settings.root.latest_folder, trunk(checkout, sources, settings)), checkout)
    end

    def self.trunk(checkout, sources, settings) = Trunk.new(revision: checkout.head, sources:, folder: settings.root.trunk_folder)

    private_class_method :trunk

    def self.at(places, checkout)
      trunk = places.trunk
      new(trunk:, releases: checkout.releases(trunk.sources, places), latest_folder: places.latest_folder)
    end

    def to_a = parts.flat_map(&:to_a)

    # Without trunk's docs, a prerelease can be all that the site has.
    def latest = releases.latest || to_a.fetch(0, trunk)

    def at_root? = to_a.any? { it.folder.root? || latest_folder.root? }

    def left_out = parts.flat_map(&:left_out)

    private def parts = [Unreleased.new(trunk:), releases]
  end
end
