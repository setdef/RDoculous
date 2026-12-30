# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later
#++

module RDoculous
  class SettingsDocument
    def initialize(layers) = @layers = layers

    def settings = Settings.new(name:, check_links:, theme:, style_sheet:, version_index:, main_page:, excluded:, sidebar:, root:, lineup:, tags:, oldest_version:, canonical_root: CanonicalRoot.of(@layers.string(CanonicalRoot::NAME)))

    def name = @layers.string("name")

    def check_links = @layers.named("check-links").none?(&:no?)

    def theme = Themes::NAMED.fetch(@layers.string("theme") || "aliki")

    def style_sheet = @layers.file("style-sheet")

    def version_index = @layers.file("version-index")

    def main_page = MainPage::DEFAULT.or(@layers.string("main-page"))

    def excluded = @layers.patterns("exclude")

    def sidebar = Sidebar.new(hidden: @layers.patterns("hide"), sections: Sections.of(@layers.named("section"), Calls.of(@layers.named("call"))))

    def root = Root::NAMED.fetch(@layers.string("root") || "index")

    def lineup = Lineup::NAMED.fetch(@layers.string("versions") || "minor")

    def tags = @layers.named(TagsSetting::NAME).first&.then { TagsSetting.new(it).release_tags } || ReleaseTags::DEFAULT

    def oldest_version = @layers.string("oldest-version")&.then { OldestVersion.of(it) } || NoOldestVersion::NONE
  end
end
