# frozen_string_literal: true

module RDoculous
  class Releases
    def initialize(tags) = @tags = tags

    def to_h = @tags.uniq(&:folder).to_h { [it, it.folder] }
  end
end
