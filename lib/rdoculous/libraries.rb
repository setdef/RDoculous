# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later
#++

require "fileutils"

module RDoculous
  class Libraries < Data.define(:source)
    NAME = "libraries"

    SOURCE = File.expand_path(NAME, File.dirname(__FILE__))

    FOLDER = SiteFolder.new([NAME])

    def initialize(source: SOURCE) = super

    def folder = FOLDER

    def write(site) = FileUtils.cp_r(source, folder.in(site))
  end
end
