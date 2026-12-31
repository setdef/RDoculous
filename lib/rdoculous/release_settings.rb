# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later
#++

module RDoculous
  class ReleaseSettings < Data.define(:lineup, :tags, :oldest_version)
    def self.in(layers) = new(lineup: Lineup::NAMED.fetch(layers.string("versions") || "minor"), tags: tags(layers), oldest_version: oldest_version(layers))

    def self.tags(layers) = layers.named("tags").first&.then { ReleaseTags.of(it.strings) } || ReleaseTags::DEFAULT

    def self.oldest_version(layers) = layers.string("oldest-version")&.then { OldestVersion.of(it) } || NoOldestVersion::NONE

    private_class_method :tags, :oldest_version

    def selection = lineup.selection(tags, oldest_version)

    def places(latest_folder, trunk) = ReleasePlaces.new(selection:, latest_folder:, trunk:)

    def listing = lineup.listing
  end
end
