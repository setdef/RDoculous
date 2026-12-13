# frozen_string_literal: true

module RDoculous
  class ExampleViewer < Data.define(:version, :files, :class_pages)
    include Part

    FOLDER = "examples"

    SECTIONS = Sections.new(all: [], catch_all: CatchAllSection::PAGES.with(file_types: FileTypes::RUBY))

    def self.of(version, files, class_pages) = new(version:, files: inside(files), class_pages:)

    def self.inside(files) = files.select { |path, _| Examples.include?(path) }.transform_keys { it.delete_prefix("#{FOLDER}/") }

    def subtitle = FOLDER

    def folders = [FOLDER]

    def main_page = MainPage::DEFAULT

    def navigation = BackLink

    def empty? = files.empty?

    def root_index(pages) = [FolderIndex.new(pages, folders)]

    def sections = SECTIONS
  end
end
