# frozen_string_literal: true

module RDoculous
  class PathPattern < Data.define(:text)
    def self.all(setting) = setting.strings.map { new(text: it) }

    # On its own, File.fnmatch? lets a trailing ** match one level only, so a
    # pattern covers a file as a .gitignore pattern does: by the file's path,
    # or by the path of any folder the file is in.
    def covers?(path) = Pathname(path).ascend.any? { matches?(it) }

    private def matches?(path) = Glob.match?(text, path.to_s)
  end
end
