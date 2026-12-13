# frozen_string_literal: true

module RDoculous
  class Contents
    LIST = Template.read("theme/list.html.erb")

    attr_reader :roots

    def initialize(roots, prefix:, current:)
      @roots = roots
      @prefix = prefix
      @current = current
    end

    def list(folder, kind) = LIST.result_with_hash(contents: self, folder:, kind:)

    def href(page) = link(page.path)

    def index_href(folder) = link(FolderIndex.path(folder))

    def current?(page) = page.path == @current

    def open?(folder) = folder.pages.any? { current?(it) }

    private def link(path) = "#{@prefix}/#{path}"
  end
end
