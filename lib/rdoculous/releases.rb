# frozen_string_literal: true

module RDoculous
  class Releases
    def initialize(tags, latest_folder:, &release)
      @tags = tags.sort_by(&:ordering).reverse
      @latest_folder = latest_folder
      @release = release
    end

    def to_a = @to_a ||= placed.map { |tag, folder| @release.call(tag, folder) }

    def latest = latest_of(to_a)

    private def placed = @tags.to_h { [it, folder(it)] }.compact

    # A prerelease above the latest release in the same minor version has
    # that minor version's folder, so the latest release's docs have no
    # place but the latest folder.
    private def folder(tag) = minor_folders.fetch(tag) { @latest_folder if tag == latest_of(@tags) }

    private def minor_folders = @tags.uniq(&:minor).to_h { [it, it.folder] }

    private def latest_of(versions) = versions.find { !it.prerelease? }
  end
end
