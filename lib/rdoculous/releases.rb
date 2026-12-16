# frozen_string_literal: true

module RDoculous
  class Releases
    def initialize(releases) = @releases = releases

    def to_a = @releases.uniq(&:folder)

    def latest = to_a.first
  end
end
