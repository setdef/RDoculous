# frozen_string_literal: true

module RDoculous
  class Section < Data.define(:title, :pattern, :calls, :groups)
    def initialize(title:, pattern:, calls: Calls::NONE, groups: Holders::NONE) = super

    def holds?(page) = pattern.covers?(page.file)

    def catch_all? = false

    def anchor_text = title || calls.folder(pattern.base)

    def folder(pages) = groups.gather(Folder.new(path: pattern.folders, pages:, called: anchor_text, calls:))
  end
end
