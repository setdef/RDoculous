# frozen_string_literal: true

module RDoculous
  class TextFiles < Data.define(:files, :options, :sidebar)
    def self.of(files, options, sidebar) = new(files: files.select(&:text?), options:, sidebar:)

    def pages = Folder.root(pages_of(files))

    def shown = Folder.root(pages_of(where { sidebar.shows?(it) }))

    def found = where { sidebar.finds?(it) }

    private def where = files.select { yield in_version(it) }

    private def in_version(file) = options.in_version(file.full_name)

    private def pages_of(list) = list.map { Page.of(it) }.reject(&:main?)
  end
end
