# frozen_string_literal: true

module RDoculous
  class Switcher < Data.define(:versions, :latest, :current)
    def self.of(project) = new(versions: project.versions, latest: project.latest, current: nil)

    def showing(version) = with(current: version)

    def shown = current || latest

    def offers_choice? = versions.size > 1

    def links = versions.map { link_to(it) }

    def link_to(version) = Link.to(version, latest:, current:)
  end
end
