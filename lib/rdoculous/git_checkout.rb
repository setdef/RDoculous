# frozen_string_literal: true

module RDoculous
  class GitCheckout < Data.define(:root, :git)
    def self.at(folder) = new(root: Git.new(folder).run("rev-parse", "--show-toplevel").chomp)

    def initialize(root:, git: Git.new(root)) = super

    def head = Revision.new(git:, name: "HEAD")

    def tags = Release::Tag.all(git)

    def documented = Sources::DOCUMENTED

    def tagged(tag) = Revision.new(git:, name: "refs/tags/#{tag.name}")
  end
end
