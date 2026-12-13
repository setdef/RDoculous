# frozen_string_literal: true

module RDoculous
  class Folder < Data.define(:path, :pages, :called)
    def initialize(path:, pages:, called: nil) = super

    def self.root(pages) = new(path: [], pages:)

    def name = path.fetch(-1)

    def anchor_text = called || Inflection.anchor_text(name)

    def own_pages = by_folder.fetch(nil, [])

    def folders = by_folder.filter_map { |name, inside| Folder.new(path: [*path, name], pages: inside) if name }

    def with_folders_below = [self, *folders.flat_map(&:with_folders_below)]

    private def by_folder = pages.group_by { it.folder_at(path.size) }
  end
end
