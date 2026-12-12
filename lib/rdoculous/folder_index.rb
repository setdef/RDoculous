# frozen_string_literal: true

module RDoculous
  class FolderIndex < Data.define(:folder, :base)
    TEMPLATE = Template.read("theme/folder_index.html.erb")

    def self.of(root, base:) = root.folders.flat_map(&:with_folders_below).map { new(it, base) }

    def self.path(folder) = RDoc::TopLevel.new([*folder.path, "index"].join("/")).http_url

    def path = FolderIndex.path(folder)

    def full_name = [*base, *folder.path].join("/")

    alias page_name full_name

    def comment = "An index of the pages in this folder."

    def description = TEMPLATE.result_with_hash(index: self)

    def folders = folder.folders.map { FolderIndex.new(it, base) }

    def href(target) = RDoc::Markup::ToHtml.gen_relative_url(path, target)
  end
end
