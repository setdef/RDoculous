# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later
#++

module RDoculous
  class SettingsDocument
    def initialize(layers) = @layers = layers

    def settings = Settings.new(name:, check_links:, appearance: Appearance.in(@layers), main_page:, excluded:, sidebar:, root:, releases: ReleaseSettings.in(@layers), canonical_root: CanonicalRoot.of(@layers.string("canonical-root")))

    def name = @layers.string("name")

    def check_links = @layers.named("check-links").none? { it.arguments.no? }

    def main_page = MainPage::DEFAULT.or(@layers.string("main-page"))

    def excluded = @layers.patterns("exclude")

    def sidebar = Sidebar.new(hidden: @layers.patterns("hide"), sections: Sections.of(@layers.named("section"), Calls.of(@layers.named("call"))))

    def root = Root::NAMED.fetch(@layers.string("root") || "index")
  end
end
