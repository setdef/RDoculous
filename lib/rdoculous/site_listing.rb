# frozen_string_literal: true

require "digest"

module RDoculous
  class SiteListing
    def initialize(folder) = @folder = folder

    def digest = Digest::SHA256.hexdigest(entries.join)

    # The path is bytes, since RDoculous only compares a recorded path with
    # another and never opens it.
    def to_h = { File.realpath(@folder).b => digest }

    private def entries = paths.map { Entry.new(path: it, stat: File.lstat(File.join(@folder, it))) }

    # With FNM_DOTMATCH, the glob lists hidden files too, and the folder
    # itself as ".".
    private def paths = (Dir.glob("**/*", File::FNM_DOTMATCH, base: @folder) - ["."]).sort
  end
end
