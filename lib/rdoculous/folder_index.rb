# frozen_string_literal: true

module RDoculous
  class FolderIndex < Data.define(:folder)
    FOLDER = "examples"

    TEMPLATE = Template.read("theme/folder_index.html.erb")

    def self.of(root) = root.named(FOLDER).flat_map(&:with_folders_below).map { new(it) }

    def path = RDoc::TopLevel.new("#{full_name}/index").http_url

    def full_name = folder.path.join("/")

    alias page_name full_name

    def comment = "An index of the examples in this folder."

    def description = TEMPLATE.result_with_hash(index: self)

    def folders = folder.folders.map { FolderIndex.new(it) }

    def href(target) = RDoc::Markup::ToHtml.gen_relative_url(path, target)
  end
end
