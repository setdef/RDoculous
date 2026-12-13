# frozen_string_literal: true

require "rdoculous"

# A Git that counts how many times it lists a tree, so a test can tell
# whether a class reads the same tree again.
class CountingGit < RDoculous::Git
  attr_reader :tree_listings

  def initialize(folder)
    super
    @tree_listings = 0
  end

  def list(arguments)
    @tree_listings += 1 if arguments.first == "ls-tree"
    super
  end
end
