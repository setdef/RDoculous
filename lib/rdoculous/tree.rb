# frozen_string_literal: true

module RDoculous
  class Tree
    def self.listed(lines) = new(lines.map { TreeEntry.parse(it) }.select(&:plain?))

    def initialize(entries) = @entries = entries

    def where = Tree.new(@entries.select { yield it.path })

    def read(git) = paths.zip(git.blobs(ids)).to_h

    def paths = @entries.map(&:path)

    private def ids = @entries.map(&:id)
  end
end
