# frozen_string_literal: true

require "fileutils"
require "stringio"

module RDoculous
  class LatestFolder
    NAME = "latest"

    FOLDER = SiteFolder.new([NAME])

    def initialize(version, look:)
      @version = version
      @look = look
    end

    def folder = FOLDER

    def write(site) = (@version.folder == SiteFolder::ROOT) ? rewrite(site) : copy(site)

    private def copy(site) = FileUtils.cp_r(@version.folder.in(site), folder.in(site))

    # The run that wrote the version's own folder has said which files it
    # left out, so this one says it to nobody.
    private def rewrite(site) = Reference.new(look: @look, version: @version, err: StringIO.new, folder: FOLDER).write(site)
  end
end
