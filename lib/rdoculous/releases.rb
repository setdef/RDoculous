# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later
#++

module RDoculous
  class Releases
    def initialize(names, latest_folder:, selection:, &release)
      @selection = selection
      @tags = selection.admitted(names).sort_by(&:ordering).reverse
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
