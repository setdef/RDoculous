# frozen_string_literal: true

require "fileutils"

module RDoculous
  class LatestFolder
    NAME = "latest"

    def initialize(version) = @version = version

    def write(site) = FileUtils.cp_r(@version.folder.in(site), File.join(site, NAME))
  end
end
