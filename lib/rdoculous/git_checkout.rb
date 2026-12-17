# frozen_string_literal: true

module RDoculous
  class GitCheckout < Data.define(:root, :git)
    def self.at(folder) = new(root: Git.new(folder).run("rev-parse", "--show-toplevel").chomp)

    def initialize(root:, git: Git.new(root)) = super

    def head = Revision.new(git:, name: "HEAD")

    # pym permit next-line NullLiteral: CommandLine calls announce on whichever checkout it has and reads nothing that announce returns, so a git checkout that returns another value than nil changes nothing a caller can see
    def announce(_err) = nil

    def releases(sources, latest_folder, selection) = Releases.new(Release::Tag.all(git), latest_folder:, selection:) { |tag, folder| Release.new(revision: tagged(tag), tag:, sources:, folder:) }

    def documented = Sources::DOCUMENTED

    def tagged(tag) = Revision.new(git:, name: "refs/tags/#{tag.name}")
  end
end
