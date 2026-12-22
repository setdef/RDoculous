# frozen_string_literal: true

module RDoculous
  module MarkdownFiles
    class VersionLists < Data.define(:versions)
      def self.beside(look) = new(versions: look.neighbors).to_a

      def to_a = [latest, others]

      private def latest = VersionList.new(title: "Latest version", versions: versions.select(&:latest))

      private def others = VersionList.new(title: "Other versions", versions: versions.reject(&:latest))
    end
  end
end
