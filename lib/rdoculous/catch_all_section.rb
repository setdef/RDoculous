# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later
#++

module RDoculous
  class CatchAllSection < Data.define(:title, :naming, :groups, :file_rules)
    def initialize(title:, naming: Naming::PAGES, groups: Holders::NONE, file_rules: FileRules::DEFAULT) = super

    PAGES_TITLE = "Pages"

    PAGES = new(title: nil)

    def covers?(_path) = false

    def selects?(path) = file_rules.lists?(path) || groups.selects?(path)

    def patterns = groups.patterns

    def catch_all? = true

    def anchor_text = title || PAGES_TITLE

    def folder(pages) = CatchAllFolder.of(self, [], pages)
  end
end
