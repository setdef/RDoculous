# frozen_string_literal: true

module RDoculous
  class Releases
    def initialize(tags, latest_folder:, selection:, &release)
      @selection = selection
      @tags = selection.admitted(tags).sort_by(&:ordering).reverse
      @latest_folder = latest_folder
      @release = release
    end

    def to_a = @to_a ||= placed.map { |tag, folder| @release.call(tag, folder) }

    def latest = latest_of(to_a)

    private def placed = @tags.to_h { [it, folder(it)] }.compact

    private def folder(tag)
      # A higher prerelease can have the folder of the latest release's series.
      series_folders.fetch(tag) { @latest_folder if tag == latest_of(@tags) }
    end

    private def series_folders = @selection.folders(@tags)

    private def latest_of(versions) = versions.find { !it.prerelease? }
  end
end
