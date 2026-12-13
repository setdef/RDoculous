# frozen_string_literal: true

module RDoculous
  class ExampleViewer < Data.define(:version, :files, :class_pages)
    include Part

    FOLDER = "examples"

    def self.of(version, files, class_pages) = new(version:, files: inside(files), class_pages:)

    def self.inside(files) = files.select { |path, _| Examples.include?(path) }.transform_keys { it.delete_prefix("#{FOLDER}/") }

    def label = version.label

    def subtitle = FOLDER

    def folders = [FOLDER]

    def main_page = MainPage::DEFAULT

    def navigation = BackLink

    def empty? = files.empty?

    def examples? = true

    def root_index(pages) = [FolderIndex.new(pages, folders)]

    def sections = Sections::DEFAULT
  end
end
