# frozen_string_literal: true

module RDoculous
  class AddedPages < Data.define(:files, :pages, :part, :main_page)
    def self.of(text, part) = new(files: text.files, pages: text.pages, part:, main_page: text.options.main_page)

    def all = MainPageCopy.of(files) + indexes

    private def indexes = root_index + FolderIndex.of(pages, base: part.folders)

    private def root_index = main_page ? [] : part.root_index(pages)
  end
end
