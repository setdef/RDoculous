# frozen_string_literal: true

module RDoculous
  class TextFiles < Data.define(:files, :options, :sidebar)
    def self.of(files, options, sidebar) = new(files: files.select(&:text?), options:, sidebar:)

    def pages = Folder.root(pages_of(files))

    def shown = pages_of(files.select { sidebar.shows?(it.in_version) })

    private def pages_of(list) = list.map { Page.of(it) }.reject(&:main?)
  end
end
