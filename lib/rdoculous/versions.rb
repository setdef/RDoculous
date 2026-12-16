# frozen_string_literal: true

module RDoculous
  class Versions < Data.define(:trunk, :releases, :latest_folder)
    def self.of(git:, sources:, root:)
      latest_folder = root.latest_folder
      new(trunk: Trunk.new(git:, sources:, folder: root.trunk_folder), releases: releases(git, sources, latest_folder), latest_folder:)
    end

    def self.releases(git, sources, latest_folder) = Releases.new(Release::Tag.all(git), latest_folder:) { |tag, folder| Release.new(git:, tag:, sources:, folder:) }

    def to_a = [trunk, *releases.to_a]

    def latest = releases.latest || trunk
  end
end
