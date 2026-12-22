# frozen_string_literal: true

require "fileutils"
require "stringio"

module RDoculous
  class LatestFolder
    NAME = "latest"

    FOLDER = SiteFolder.new([NAME])

    # The latest version's docs are in this folder already when it is the
    # version's own folder, as when a prerelease has the folder of the latest
    # release's minor version.
    def self.parts(version, look:, folder: FOLDER) = (version.folder == folder) ? [] : [new(version, look:, folder:)]

    attr_reader :folder

    def initialize(version, look:, folder: FOLDER)
      @version = version
      @look = look
      @folder = folder
    end

    def write(site) = copyable? ? copy(site) : rewrite(site)

    # The root holds every other folder, and a page leads its links to the
    # site's root by the depth of the folder it was written for, so a copy
    # stands in for the version's folder only when neither is the root, and
    # only when its pages give no address of their own folder.
    private def copyable? = !(@look.addressed? || at_root?)

    private def at_root? = [folder, @version.folder].any?(&:root?)

    private def copy(site) = FileUtils.cp_r(@version.folder.in(site), folder.in(site))

    # The run that wrote the version's own folder has said which files it
    # left out, so this one says it to nobody.
    private def rewrite(site) = Reference.new(look: @look, version: @version, err: StringIO.new, folder:).write(site)
  end
end
