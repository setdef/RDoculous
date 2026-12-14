# frozen_string_literal: true

module RDoculous
  class Section < Data.define(:title, :pattern, :naming, :groups, :file_types)
    def initialize(title:, pattern:, naming: Naming::PAGES, groups: Holders::NONE, file_types: FileTypes::NONE) = super

    def covers?(path) = pattern.covers?(path)

    def selects?(path) = Sources.page?(path) || file_types.include?(path)

    def catch_all? = false

    def anchor_text = title || naming.calls.folder(pattern.base)

    def folder(pages) = Folder.of(self, pattern.folders, pages)
  end
end
