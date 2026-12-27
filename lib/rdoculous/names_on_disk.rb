# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: MIT-0
#++

module RDoculous
  class NamesOnDisk
    def initialize(disk)
      @disk = disk
      @folders = {}
    end

    def in_place_of(path) = folder_of(path).in_place_of(path)

    private def folder_of(path)
      folder = File.dirname(path)
      # A site has thousands of files in a folder, so each folder is listed once.
      @folders[folder] ||= Folder.new(@disk, folder)
    end
  end
end
