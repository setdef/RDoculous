# frozen_string_literal: true

module RDoculous
  class Revision
    def initialize(git:, point:)
      @git = git
      @point = point
    end

    def place = "the commit that #{@point.name} points to"

    def listed = tree.paths

    def read(paths) = tree.where { paths.include?(it) }.read(@git)

    def hosting = Remote.of(@git)&.hosting(@point.ref) || NoHosting::NONE

    private def tree = @tree ||= Tree.listed(@git.list(["ls-tree", "-r", "-z", @point.id]))
  end
end
