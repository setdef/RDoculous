# frozen_string_literal: true

module RDoculous
  class Section < Data.define(:title, :pattern)
    def self.of(setting) = at(setting.strings.first, path: setting.property("path"))

    def self.at(title, path:) = path ? new(title:, pattern: PathPattern.new(text: path)) : CatchAllSection.new(title:)

    def holds?(page) = pattern.covers?(page.file)

    def catch_all? = false

    def anchor_text = title || Inflection.anchor_text(pattern.name)

    def folder(pages) = Folder.new(path: pattern.folders, pages:, called: anchor_text)
  end
end
