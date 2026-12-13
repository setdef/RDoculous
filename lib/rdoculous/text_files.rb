# frozen_string_literal: true

module RDoculous
  class TextFiles < Data.define(:files, :options)
    def self.of(files, options) = new(files: files.select(&:text?), options:)

    def pages = Folder.root(pages_of(files))

    def shown(sidebar) = Folder.root(pages_of(files.select { listed?(it, sidebar) }))

    private def listed?(file, sidebar) = sidebar.shows?(options.in_version(file.full_name))

    private def pages_of(list) = list.map { Page.of(it) }.reject(&:main?)
  end
end
