# frozen_string_literal: true

module RDoculous
  class Theme
    class Location < Data.define(:folder, :canonical_root)
      def self.of(project) = new(canonical_root: project.canonical_root)

      def initialize(folder: SiteFolder::ROOT, canonical_root: NoCanonicalRoot::NONE) = super

      def at(folder) = with(folder:)

      def address(page = "") = canonical_root.address(folder, page)

      def addressed? = canonical_root.addressed?
    end
  end
end
