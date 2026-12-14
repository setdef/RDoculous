# frozen_string_literal: true

module RDoculous
  class AddedPages < Data.define(:files, :pages)
    def self.of(text) = new(files: text.files, pages: text.pages)

    def all = MainPageCopy.of(files) + FolderIndex.of(pages)
  end
end
