# frozen_string_literal: true

module RDoculous
  class ExampleViewer < Data.define(:label, :files, :class_pages)
    include Part

    FOLDER = "examples"

    def self.of(label, files, class_pages) = new(label:, files: inside(files), class_pages:)

    def self.inside(files) = files.select { |path, _| Examples.include?(path) }.transform_keys { it.delete_prefix("#{FOLDER}/") }

    def subtitle = FOLDER

    def folders = [FOLDER]

    def main_page = MainPage::DEFAULT

    def navigation = BackLink

    def empty? = files.empty?

    def place(options) = options.tap { it.place(folders, class_pages:) }

    def root_index(pages) = [FolderIndex.new(pages, folders)]
  end
end
