# frozen_string_literal: true

module RDoculous
  class Switcher < Data.define(:versions, :latest, :current)
    def self.of(project) = new(versions: project.versions, latest: project.latest, current: nil)

    def showing(version) = with(current: version)

    def offers_choice? = versions.size > 1

    def links = versions.map { Link.to(it, latest:, current:) }

    def site_root(version_root) = [nil, Site::ROOT].include?(current&.folder) ? version_root : version_root.join("..")
  end
end
