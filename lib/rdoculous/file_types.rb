# frozen_string_literal: true

module RDoculous
  class FileTypes < Data.define(:extensions)
    NONE = new(extensions: [])

    RUBY = new(extensions: [".rb"])

    def include?(path) = extensions.include?(File.extname(path))
  end
end
