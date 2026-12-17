# frozen_string_literal: true

module RDoculous
  class Versions < Data.define(:trunk, :releases, :latest_folder)
    def self.of(checkout:, sources:, settings:)
      latest_folder = settings.root.latest_folder
      new(trunk: trunk(checkout, sources, settings), releases: checkout.releases(sources, latest_folder, settings.selection), latest_folder:)
    end

    def self.trunk(checkout, sources, settings) = Trunk.new(revision: checkout.head, sources:, folder: settings.root.trunk_folder)

    private_class_method :trunk

    def to_a = [trunk, *releases.to_a]

    def latest = releases.latest || trunk
  end
end
