# frozen_string_literal: true

module RDoculous
  class Folder < Data.define(:path, :pages)
    def self.root(pages) = new(path: [], pages:)

    def name = path.last

    def own_pages = by_folder.fetch(nil, [])

    def folders = by_folder.filter_map { |name, inside| Folder.new(path: [*path, name], pages: inside) if name }

    def named(name) = folders.select { it.name == name }

    def with_folders_below = [self, *folders.flat_map(&:with_folders_below)]

    private def by_folder = pages.group_by { it.folder_at(path.size) }
  end
end
