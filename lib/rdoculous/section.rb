# frozen_string_literal: true

module RDoculous
  class Section < Data.define(:title, :pattern, :calls, :groups, :file_types)
    def initialize(title:, pattern:, calls: Calls::NONE, groups: Holders::NONE, file_types: FileTypes::NONE) = super

    def holds?(page) = covers?(page.file)

    def covers?(path) = pattern.covers?(path)

    def catch_all? = false

    def site = nil

    def standing_alone = StandaloneSection.new(title:, pattern:, calls:, groups:, file_types:)

    def anchor_text = title || calls.folder(pattern.base)

    def folder(pages) = groups.gather(Folder.new(path: pattern.folders, pages:, called: anchor_text, calls:))
  end
end
