# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later
#++

module RDoculous
  class Revision
    def initialize(git:, point:)
      @git = git
      @point = point
    end

    def place = "the commit that #{@point.name} points to"

    def listed = tree.paths

    # Whoever committed a file chose who can see it.
    def doubtful = NoFile

    def documented(options) = Worktree.holding(read(listed)) { it.documented(options) }

    def read(paths) = tree.where { paths.include?(it) }.read(@git)

    def rdoc_options = @rdoc_options ||= RDocOptions.new(read([RDocOptions::PATH]).values.join)

    def hosting = Remote.of(@git)&.hosting(@point.ref, @git.prefix) || NoHosting::NONE

    def surroundings = @surroundings ||= Surroundings.new(root: RootPath.new(@git.prefix), files: HeldFiles.new(git: @git, point: @point, hosting:))

    private def tree = @tree ||= Tree.listed(@git.list(["ls-tree", "-r", "-z", @point.id]))
  end
end
