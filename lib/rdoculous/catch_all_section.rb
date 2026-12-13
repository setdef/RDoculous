# frozen_string_literal: true

module RDoculous
  class CatchAllSection < Data.define(:title, :calls, :groups)
    def initialize(title:, calls: Calls::NONE, groups: Holders::NONE) = super

    PAGES_TITLE = "Pages"

    PAGES = new(title: nil)

    def holds?(_page) = false

    def catch_all? = true

    def anchor_text = title || PAGES_TITLE

    def folder(pages) = groups.gather(Folder.new(path: [], pages:, called: anchor_text, calls:))
  end
end
