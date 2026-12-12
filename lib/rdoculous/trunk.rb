# frozen_string_literal: true

module RDoculous
  class Trunk
    include Documented

    def self.plain_file?(file) = File.file?(file) && File.realpath(file) == file

    attr_reader :main_page

    def initialize(git:, root:, main_page: MainPage::DEFAULT)
      @git = git
      @root = File.realpath(root)
      @main_page = main_page
    end

    def folder = "trunk"

    def label = "trunk"

    def listed = @git.list(%w[ls-files -z --cached --others --exclude-standard])

    def read(paths) = plain(listed & paths).to_h { [it, contents(it)] }

    private def contents(path) = File.binread(full(path))

    private def plain(paths) = paths.select { Trunk.plain_file?(full(it)) }

    private def full(path) = File.join(@root, path)
  end
end
