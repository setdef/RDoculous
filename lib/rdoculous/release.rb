# frozen_string_literal: true

module RDoculous
  class Release
    include Documented

    TAG = /\Av\d+\.\d+\.\d+\z/

    def self.all(git, main_page: MainPage::DEFAULT) = tags(git).map { new(git:, tag: it, main_page:) }.uniq(&:folder)

    def self.tags(git) = git.run("tag", "--list", "--sort=-version:refname").split("\n").grep(TAG)

    attr_reader :label, :main_page

    def initialize(git:, tag:, main_page: MainPage::DEFAULT)
      @git = git
      @label = tag
      @main_page = main_page
    end

    def folder = label.rpartition(".").first

    def listed = tree.paths

    def read(paths) = tree.where { paths.include?(it) }.read(@git)

    private def tree = Tree.listed(@git.list(["ls-tree", "-r", "-z", "refs/tags/#{label}"]))
  end
end
