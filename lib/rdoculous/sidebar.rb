# frozen_string_literal: true

module RDoculous
  class Sidebar < Data.define(:hidden, :sections)
    def initialize(hidden:, sections: Sections::DEFAULT) = super

    DEFAULT = new(hidden: [])

    def page_of(file) = kind(file.full_name).of(file)

    def folders(pages) = sections.folders(pages.select { shows?(it.file) })

    private def kind(path) = sections.lists_file?(path) ? SourcePage : Page

    private def shows?(path) = hidden.none? { it.covers?(path) }
  end
end
