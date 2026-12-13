# frozen_string_literal: true

module RDoculous
  class PathPattern < Data.define(:text)
    FIXED = /\A[^*?\[{\\]+/

    FOLDERS = %r(\A[^*?\[{\\]*/)

    def self.all(settings) = settings.flat_map(&:strings).map { new(text: it) }

    def covers?(path) = Pathname(path).ascend.any? { matches?(it) }

    def name = File.basename(text[FIXED] || text)

    def folders = text[FOLDERS].to_s.split("/")

    private def matches?(path) = Glob.match?(text, path.to_s)
  end
end
