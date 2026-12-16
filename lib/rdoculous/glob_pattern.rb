# frozen_string_literal: true

module RDoculous
  class GlobPattern < Data.define(:text)
    def include?(path) = Glob.match?(text, path)
  end
end
