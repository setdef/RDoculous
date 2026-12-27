# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later
#++

module RDoculous
  class Section < Data.define(:title, :pattern, :naming, :groups, :file_rules)
    def initialize(title:, pattern:, naming: Naming::PAGES, groups: Holders::NONE, file_rules: FileRules::DEFAULT) = super

    def covers?(path) = pattern.covers?(path)

    def selects?(path) = Sources.page?(path) || file_rules.lists?(path)

    def patterns = [pattern, *groups.patterns]

    def catch_all? = false

    def anchor_text = title || naming.calls.folder(stem.names)

    def folder(pages) = Folder.of(self, stem.folders, pages)

    private def stem = pattern.stem
  end
end
