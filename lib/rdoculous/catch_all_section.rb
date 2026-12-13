# frozen_string_literal: true

module RDoculous
  class CatchAllSection < Data.define(:title, :naming, :groups, :file_types)
    def initialize(title:, naming: Naming::PAGES, groups: Holders::NONE, file_types: FileTypes::NONE) = super

    PAGES_TITLE = "Pages"

    PAGES = new(title: nil)

    def holds?(_page) = false

    def covers?(_path) = false

    def catch_all? = true

    def anchor_text = title || PAGES_TITLE

    def folder(pages) = groups.gather(Folder.new(path: [], pages:, called: anchor_text, naming:))
  end
end
