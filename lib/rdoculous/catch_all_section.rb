# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later
#++

module RDoculous
  class CatchAllSection < Data.define(:title, :naming, :groups, :file_types)
    def initialize(title:, naming: Naming::PAGES, groups: Holders::NONE, file_types: FileTypes::NONE) = super

    PAGES_TITLE = "Pages"

    PAGES = new(title: nil)

    def covers?(_path) = false

    def selects?(path) = file_types.include?(path) || groups.selects?(path)

    def catch_all? = true

    def anchor_text = title || PAGES_TITLE

    def folder(pages) = CatchAllFolder.of(self, [], pages)
  end
end
