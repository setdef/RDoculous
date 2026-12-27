# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later
#++

require "fileutils"

module RDoculous
  class LatestFolder
    NAME = "latest"

    FOLDER = SiteFolder.new([NAME])

    def self.parts(version, look:, folder: FOLDER)
      # The latest folder is a release's own when a prerelease has the folder of
      # its series.
      (version.folder == folder) ? [] : [new(version, look:, folder:)]
    end

    attr_reader :folder

    def initialize(version, look:, folder: FOLDER)
      @version = version
      @look = look
      @folder = folder
    end

    def write(site) = copyable? ? copy(site) : rewrite(site)

    private def copyable?
      # A page leads to the site's other folders by its own folder's depth, and
      # gives that folder's address.
      !(@look.showing(@version).address || at_root?)
    end

    private def at_root? = [folder, @version.folder].any?(&:root?)

    private def copy(site) = FileUtils.cp_r(@version.folder.in(site), folder.in(site))

    private def rewrite(site)
      # The run that wrote the version's own folder has reported what it left
      # out, and printed RDoc's warnings.
      Silence.during { Reference.new(look: @look, version: @version, folder:).write(site) }
    end
  end
end
