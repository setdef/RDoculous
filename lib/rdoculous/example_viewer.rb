# frozen_string_literal: true

module RDoculous
  class ExampleViewer < Data.define(:version, :files, :class_pages)
    include Part
    include Separate

    FOLDER = "examples"

    SECTIONS = Sections.new(all: [], catch_all: CatchAllSection::PAGES.with(file_types: FileTypes::RUBY))

    def self.of(version, files, class_pages) = new(version:, files: inside(files), class_pages:)

    def self.inside(files) = files.select { |path, _| Examples.include?(path) }.transform_keys { it.delete_prefix("#{FOLDER}/") }

    def subtitle = FOLDER

    def folders = [FOLDER]

    def sections = SECTIONS
  end
end
