# frozen_string_literal: true

module RDoculous
  class TextFiles < Data.define(:files, :sidebar)
    def self.of(files, sidebar) = new(files: files.select(&:text?), sidebar:)

    def pages = Folder.root(all)

    def folders = sidebar.folders(all)

    private def all = files.map { sidebar.page_of(it) }
  end
end
