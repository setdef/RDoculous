# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later
#++

module RDoculous
  class Switcher < Data.define(:versions, :latest, :current, :latest_files)
    def self.of(project) = new(versions: project.versions, latest: project.latest, current: nil)

    def initialize(versions:, latest:, current:, latest_files: MarkdownFiles::PageFiles::NONE) = super

    def showing(version) = with(current: version)

    def knowing(latest_files) = with(latest_files:)

    def latest_file(page) = latest_files.of(page)

    def shown = current || latest

    def latest? = link_to(shown).latest

    # Versions#latest is trunk when no version has docs.
    def listed_latest = [latest] & versions

    def latest_label = listed_latest.map(&:label).first

    def offers_choice? = versions.size > 1

    def links = versions.map { link_to(it) }

    def link_to(version) = Link.to(version, latest:, current:)
  end
end
