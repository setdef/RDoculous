# frozen_string_literal: true

module RDoculous
  class Revision
    def initialize(git:, name:)
      @git = git
      @name = name
    end

    def place = "the commit that #{@name} points to"

    def listed = tree.paths

    def read(paths) = tree.where { paths.include?(it) }.read(@git)

    private def tree = @tree ||= Tree.listed(@git.list(["ls-tree", "-r", "-z", @name]))
  end
end
