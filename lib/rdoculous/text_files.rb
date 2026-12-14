# frozen_string_literal: true

module RDoculous
  class TextFiles < Data.define(:files, :sidebar)
    def self.of(files, sidebar) = new(files: files.select(&:text?), sidebar:)

    def pages = Folder.root(all)

    def shown = all.select { sidebar.shows?(it.file) }

    private def all = files.map { page_of(it) }.reject(&:main?)

    private def page_of(file) = (sidebar.sections.lists_file?(file.full_name) ? SourcePage : Page).of(file)
  end
end
