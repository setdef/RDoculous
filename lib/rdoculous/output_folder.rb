# frozen_string_literal: true

require "fileutils"
require "tmpdir"

module RDoculous
  class OutputFolder
    MARKER = ".rdoculous-site"

    # Dir.mktmpdir makes a folder that only its owner can read, and a web
    # server that serves the site may run as another user.
    READABLE = 0o777 & ~File.umask

    def initialize(path) = @path = File.expand_path(path)

    def to_s = @path

    def replace(&)
      refuse_foreign_folder
      FileUtils.mkdir_p(parent)
      build(Dir.mktmpdir(".rdoculous-", parent), &)
    end

    # Dir.mktmpdir's block form raises when its folder is gone at the end of
    # the block, as it is once swap has moved it into place, on Ruby 4.0.10.
    private def build(folder)
      yield folder
      swap(folder)
    ensure
      FileUtils.rm_rf(folder)
    end

    private def swap(folder)
      File.write(File.join(folder, MARKER), "RDoculous wrote this folder, and replaces all of it on its next build.\n")
      File.chmod(READABLE, folder)
      FileUtils.rm_rf(@path)
      File.rename(folder, @path)
    end

    private def parent = File.dirname(@path)

    private def refuse_foreign_folder
      raise Error, "#{@path} holds files that RDoculous didn't write; name an empty folder, or one RDoculous built, with --output" if File.exist?(@path) && !ours?
    end

    private def ours? = File.directory?(@path) && (Dir.empty?(@path) || File.file?(File.join(@path, MARKER)))
  end
end
