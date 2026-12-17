# frozen_string_literal: true

module RDoculous
  class Releases
    def initialize(tags, latest_folder:, series:, &release)
      @tags = tags.sort_by(&:ordering).reverse
      @latest_folder = latest_folder
      @series = series
      @release = release
    end

    def to_a = @to_a ||= placed.map { |tag, folder| @release.call(tag, folder) }

    def latest = latest_of(to_a)

    private def placed = @tags.to_h { [it, folder(it)] }.compact

    # A prerelease above the latest release in the same series has that
    # series' folder, so the latest release's docs have no place but the
    # latest folder.
    private def folder(tag) = series_folders.fetch(tag) { @latest_folder if tag == latest_of(@tags) }

    private def series_folders = @series.folders(@tags)

    private def latest_of(versions) = versions.find { !it.prerelease? }
  end
end
