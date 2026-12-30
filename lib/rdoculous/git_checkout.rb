# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later
#++

module RDoculous
  class GitCheckout < Data.define(:root, :git)
    def self.at(folder) = new(root: ProjectRoot.of(Git.new(folder)).path)

    def initialize(root:, git: Git.new(root)) = super

    def within(path) = GitCheckout.new(root: File.join(root, path))

    def above = ProjectRoot.of(git).above.map { GitCheckout.new(root: it) }

    def head = Revision.new(git:, point: Head.new(git))

    # pym permit next-line NullLiteral: CommandLine calls announce on whichever checkout it has and reads nothing that announce returns, so a git checkout that returns another value than nil changes nothing a caller can see
    def announce(_console) = nil

    def releases(sources, latest_folder, selection) = Releases.new(Git::Tags.new(git), places: ReleasePlaces.new(selection:, latest_folder:)) { |tag, folder| Release.new(revision: tagged(tag), tag:, sources:, folder:) }

    def tagged(tag) = Revision.new(git:, point: tag)
  end
end
