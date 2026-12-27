# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later
#++

module RDoculous
  class SettingsDocument
    def initialize(document) = @document = document

    def settings = Settings.new(name:, check_links:, style:, version_index:, main_page:, excluded:, sidebar:, root:, lineup:, tags: TagsSetting.release_tags(@document), oldest_version:, canonical_root: CanonicalRoot.of(string(CanonicalRoot::NAME)))

    def name = string("name")

    def check_links = @document.get_arg("check-links")&.as_bool != false

    def style = Theme::Style.new(theme: Themes::NAMED.fetch(string("theme") || "aliki"), sheets: [string("style-sheet")].compact)

    def version_index = string("version-index")

    def main_page = MainPage::DEFAULT.or(string("main-page"))

    def excluded = patterns("exclude")

    def sidebar = Sidebar.new(hidden: patterns("hide"), sections: Sections.of(all("section"), Calls.of(all("call"))))

    def root = Root::NAMED.fetch(string("root") || "index")

    def lineup = Lineup::NAMED.fetch(string("versions") || "minor")

    def oldest_version = string("oldest-version")&.then { OldestVersion.of(it) } || NoOldestVersion::NONE

    private def string(name) = @document.get_arg(name)&.as_string

    private def patterns(name) = PathPattern.all(all(name))

    private def all(name) = Setting.by_name(@document).fetch(name, [])
  end
end
