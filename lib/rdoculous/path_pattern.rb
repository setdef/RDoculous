# frozen_string_literal: true

module RDoculous
  class PathPattern < Data.define(:text)
    def self.all(settings) = settings.flat_map(&:strings).map { new(text: it) }

    def covers?(path) = Pathname(path).ascend.any? { matches?(it) }

    private def matches?(path) = Glob.match?(text, path.to_s)
  end
end
