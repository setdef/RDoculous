# frozen_string_literal: true

module RDoculous
  class Section < Data.define(:title, :pattern, :calls)
    def initialize(title:, pattern:, calls: Calls::NONE) = super

    def self.of(setting, calls) = at(setting.strings.first, path: setting.property("path"), calls: calls.inside(Call.calls_in(setting)))

    def self.at(title, path:, calls:) = path ? new(title:, pattern: PathPattern.new(text: path), calls:) : CatchAllSection.new(title:, calls:)

    def holds?(page) = pattern.covers?(page.file)

    def catch_all? = false

    def anchor_text = title || calls.folder(pattern.base)

    def folder(pages) = Folder.new(path: pattern.folders, pages:, called: anchor_text, calls:)
  end
end
