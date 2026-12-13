# frozen_string_literal: true

require "fileutils"

module RDoculous
  class LatestFolder
    NAME = "latest"

    def initialize(release) = @release = release

    def write(site) = FileUtils.cp_r(File.join(site, @release.folder), File.join(site, NAME))
  end
end
