# frozen_string_literal: true

module RDoculous
  class FileTypes < Data.define(:extensions)
    NONE = new(extensions: [])

    RUBY = new(extensions: [".rb"])

    def self.of(setting) = new(extensions: setting.to_s.scan(/[^,\s]+/).map { ".#{it}" })

    def include?(path) = extensions.include?(File.extname(path)) && !Sources.page?(path)
  end
end
