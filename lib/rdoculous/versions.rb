# frozen_string_literal: true

module RDoculous
  class Versions < Data.define(:trunk, :releases, :latest_folder)
    def self.of(checkout:, sources:, root:)
      latest_folder = root.latest_folder
      new(trunk: Trunk.new(revision: checkout.head, sources:, folder: root.trunk_folder), releases: releases(checkout, sources, latest_folder), latest_folder:)
    end

    def self.releases(checkout, sources, latest_folder) = Releases.new(checkout.tags, latest_folder:) { |tag, folder| Release.new(revision: checkout.tagged(tag), tag:, sources:, folder:) }

    def to_a = [trunk, *releases.to_a]

    def latest = releases.latest || trunk
  end
end
