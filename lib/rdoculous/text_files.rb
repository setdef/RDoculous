# frozen_string_literal: true

module RDoculous
  class TextFiles < Data.define(:files, :sidebar)
    def self.of(files, sidebar) = new(files: files.select(&:text?), sidebar:)

    def pages = Folder.root(pages_of(files))

    def shown = pages_of(files.select { sidebar.shows?(it.full_name) })

    private def pages_of(list) = list.map { page_of(it) }.reject(&:main?)

    private def page_of(file) = (sidebar.sections.lists_file?(file.full_name) ? SourcePage : Page).of(file)
  end
end
