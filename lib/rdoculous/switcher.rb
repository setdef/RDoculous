# frozen_string_literal: true

module RDoculous
  class Switcher < Data.define(:versions, :latest, :current)
    LATEST = " (latest)"

    def self.of(project) = new(versions: project.versions, latest: project.latest, current: nil)

    def showing(version) = with(current: version)

    def links = versions.map { link(it) }

    private def link(version) = Link.new(name: name(version), folder: version.folder, current: current?(version))

    private def name(version) = "#{version.label}#{LATEST if latest?(version)}"

    private def current?(version) = version.folder == current&.folder

    private def latest?(version) = version.folder == latest&.folder
  end
end
