# frozen_string_literal: true

module RDoculous
  class Section < Data.define(:title, :pattern, :naming, :groups, :file_types)
    def initialize(title:, pattern:, naming: Naming::PAGES, groups: Holders::NONE, file_types: FileTypes::NONE) = super

    def holds?(page) = covers?(page.file)

    def covers?(path) = pattern.covers?(path)

    def catch_all? = false

    def anchor_text = title || naming.calls.folder(pattern.base)

    def folder(pages) = groups.gather(Folder.new(path: pattern.folders, pages:, called: anchor_text, naming:))
  end
end
