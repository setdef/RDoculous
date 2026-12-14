# frozen_string_literal: true

module RDoculous
  class Contents < Data.define(:roots, :prefix, :current)
    LIST = Template.read("theme/list.html.erb")

    def list(folder, kind) = LIST.result_with_hash(contents: self, folder:, kind:)

    def href(page) = link(page.path)

    def index_href(folder) = link(FolderIndex.path(folder))

    def current?(page) = page.path == current

    def open?(folder) = folder.pages.any? { current?(it) }

    private def link(path) = "#{prefix}/#{path}"
  end
end
