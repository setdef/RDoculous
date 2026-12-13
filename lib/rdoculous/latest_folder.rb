# frozen_string_literal: true

require "fileutils"

module RDoculous
  class LatestFolder
    NAME = "latest"

    def initialize(version) = @version = version

    def write(site) = FileUtils.cp_r(File.join(site, @version.folder), File.join(site, NAME))
  end
end
