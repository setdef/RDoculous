# frozen_string_literal: true

require "fileutils"
require "tmpdir"

module RDoculous
  class OutputFolder
    READABLE = 0o777 & ~File.umask

    def initialize(path, built_sites)
      @path = File.expand_path(path)
      @built_sites = built_sites
    end

    def to_s = @path

    def replace(&)
      refuse_foreign_folder
      FileUtils.mkdir_p(parent)
      # Not Dir.mktmpdir's block form, which raised on Ruby 4.0.10 when its
      # folder was gone at the end of the block, as it is once swap has moved
      # it into place. Ruby 4.1.0-preview2 doesn't raise (checked 2026-12-13).
      build(Dir.mktmpdir(".rdoculous-", parent), &)
    end

    private def build(folder)
      yield folder
      swap(folder)
    ensure
      FileUtils.rm_rf(folder)
    end

    private def swap(folder)
      # Dir.mktmpdir makes a folder that only its owner can read, and a web
      # server that serves the site may run as another user.
      File.chmod(READABLE, folder)
      # A signal between renaming the old site aside and renaming the new one
      # into its place would leave the output folder missing, one during the
      # old site's deletion would leave half of it beside the output folder,
      # and one before the record would leave the new site unrecorded.
      Thread.handle_interrupt(SignalException => :never) do
        put_in_place(folder)
        # Recorded once in place, so that the record lists the site as a
        # reader finds it.
        @built_sites.record(@path)
      end
    end

    private def put_in_place(folder)
      # Renamed aside, not deleted first, so that the output folder is never
      # missing; its deletion is the last step.
      retired = "#{folder}.retired"
      File.rename(@path, retired) if File.exist?(@path)
      File.rename(folder, @path)
      FileUtils.rm_rf(retired)
    end

    private def parent = File.dirname(@path)

    private def refuse_foreign_folder
      raise Error, "#{@path} holds files that RDoculous didn't write; name an empty folder, or one RDoculous built, with --output" if File.exist?(@path) && !ours?
    end

    private def ours? = File.directory?(@path) && (Dir.empty?(@path) || @built_sites.built?(@path))
  end
end
