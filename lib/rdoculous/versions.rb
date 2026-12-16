# frozen_string_literal: true

module RDoculous
  class Versions < Data.define(:trunk, :releases, :latest_folder)
    def self.of(git:, sources:, root:) = new(trunk: Trunk.new(git:, sources:, folder: root.trunk_folder), releases: releases(git, sources), latest_folder: root.latest_folder)

    def self.releases(git, sources) = Releases.new(Release::Tag.all(git)).to_h.map { |tag, folder| Release.new(git:, tag:, sources:, folder:) }

    def to_a = [trunk, *releases]

    def latest = releases.first || trunk
  end
end
