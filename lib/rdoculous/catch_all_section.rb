# frozen_string_literal: true

module RDoculous
  class CatchAllSection < Data.define(:title, :calls, :groups, :file_types)
    def initialize(title:, calls: Calls::NONE, groups: Holders::NONE, file_types: FileTypes::NONE) = super

    PAGES_TITLE = "Pages"

    PAGES = new(title: nil)

    def holds?(_page) = false

    def covers?(_path) = false

    def catch_all? = true

    def site = nil

    def anchor_text = title || PAGES_TITLE

    def folder(pages) = groups.gather(Folder.new(path: [], pages:, called: anchor_text, calls:))
  end
end
