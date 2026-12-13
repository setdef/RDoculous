# frozen_string_literal: true

module RDoculous
  class CatchAllSection < Data.define(:title, :calls)
    def initialize(title:, calls: Calls::NONE) = super

    PAGES_TITLE = "Pages"

    PAGES = new(title: nil)

    def holds?(_page) = false

    def catch_all? = true

    def anchor_text = title || PAGES_TITLE

    def folder(pages) = Folder.new(path: [], pages:, called: anchor_text, calls:)
  end
end
