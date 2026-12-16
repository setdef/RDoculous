# frozen_string_literal: true

module RDoculous
  class Releases
    def initialize(tags) = @tags = tags.sort.reverse

    def to_h = @tags.uniq(&:minor).to_h { [it, it.folder] }
  end
end
