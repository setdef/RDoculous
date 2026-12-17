# frozen_string_literal: true

module RDoculous
  class Versions < Data.define(:trunk, :releases, :latest_folder)
    def self.of(checkout:, sources:, root:)
      latest_folder = root.latest_folder
      new(trunk: Trunk.new(revision: checkout.head, sources:, folder: root.trunk_folder), releases: checkout.releases(sources, latest_folder, Series.new(MinorVersion)), latest_folder:)
    end

    def to_a = [trunk, *releases.to_a]

    def latest = releases.latest || trunk
  end
end
