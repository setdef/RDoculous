# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later
#++

module RDoculous
  class Project
    def self.of(checkout, settings_file = SettingsFile.in(checkout)) = new(checkout, settings: settings_file.settings)

    def initialize(checkout, settings: Settings::DEFAULT)
      @checkout = checkout
      @settings = settings
    end

    def root = @checkout.root

    def name = @settings.name || File.basename(root)

    def check_links? = @settings.check_links?

    def sidebar = @settings.sidebar

    def canonical_root = @settings.canonical_root

    def style(folder) = @settings.style.copied { Copy.new(folder).write(committed(*it)) }

    def version_index = committed(@settings.version_index).first&.then { |path, text| IndexTemplate.of(path, text) } || IndexTemplate::DEFAULT

    def front_pages(look) = @settings.root.front_pages { FrontParts.new(look:, template: version_index).to_a }

    def versions = all_versions.to_a

    def latest = all_versions.latest

    def latest_folder = all_versions.latest_folder

    private def committed(*paths) = paths.compact.then { it.empty? ? {} : all_versions.trunk.read(it) }

    private def sources = Sources.new(main_page: @settings.main_page, excluded: @settings.excluded, sections: sidebar.sections, documented: @checkout.documented)

    private def all_versions = @all_versions ||= Versions.of(checkout: @checkout, sources:, settings: @settings)
  end
end
