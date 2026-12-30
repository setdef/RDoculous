# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later
#++

module RDoculous
  class Settings < Data.define(:name, :check_links, :appearance, :main_page, :excluded, :sidebar, :root, :releases, :canonical_root)
    def self.of(layers) = SettingsDocument.new(layers).settings

    DEFAULT = of(SettingsLayers.new(all: []))

    def beneath(root, name) = with(canonical_root: canonical_root.or(root.beneath(name).url))

    def check_links? = check_links

    def sources = Sources.new(main_page:, excluded:, sections: sidebar.sections)
  end
end
