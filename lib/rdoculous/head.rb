# frozen_string_literal: true

module RDoculous
  class Head
    def initialize(git) = @git = git

    def name = "HEAD"

    def id = @id ||= @git.run("rev-list", "--max-count=1", name, "--").chomp

    alias ref id
  end
end
