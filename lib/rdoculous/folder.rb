# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later
#++

module RDoculous
  class Folder < Data.define(:path, :pages, :called, :naming, :groups)
    def initialize(path:, pages:, called: nil, naming: Naming::PAGES, groups: []) = super

    def self.root(pages) = new(path: [], pages:)

    def self.of(section, path, pages) = section.groups.gather(new(path:, pages:, called: section.anchor_text, naming: section.naming))

    def catch_all? = false

    def name = path.fetch(-1)

    def anchor_text = called || naming.folder(path)

    def anchor_text_of(page) = naming.page(page)

    def listed_pages = [*pages, *groups.flat_map(&:pages)]

    def own_pages = by_folder.fetch(nil, [])

    def folders = by_folder.filter_map { |name, inside| Folder.new(path: [*path, name], pages: inside, naming:) if name }

    def with_folders_below = [self, *folders.flat_map(&:with_folders_below)]

    private def by_folder = pages.group_by { it.folder_at(path.size) }
  end
end
