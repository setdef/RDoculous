# frozen_string_literal: true

module RDoculous
  class Contents
    LIST = Template.read("theme/list.html.erb")

    def initialize(root, prefix:, current:)
      @root = root
      @prefix = prefix
      @current = current
    end

    def empty? = @root.pages.empty?

    def to_s = list(@root, "nav-list")

    def list(folder, kind) = LIST.result_with_hash(contents: self, folder:, kind:)

    def href(page) = link(page.path)

    def index_href(folder) = link(FolderIndex.new(folder).path)

    def current?(page) = page.path == @current

    def open?(folder) = folder.pages.any? { current?(it) }

    private def link(path) = "#{@prefix}/#{path}"
  end
end
