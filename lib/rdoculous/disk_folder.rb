# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: MIT-0
#++

module RDoculous
  class DiskFolder
    def initialize(path) = @path = Pathname(path)

    def names(path)
      folder = @path.join(path)
      # The disk's bytes are UTF-8, as the pages' paths are, whatever the
      # locale says.
      folder.directory? ? Dir.children(folder, encoding: Encoding::UTF_8) : []
    end

    def entry(path)
      # Of a link itself, since it's an entry beside the file that it leads to.
      @path.join(path).lstat.then { [it.dev, it.ino] }
    rescue SystemCallError
      nil
    end

    def folder?(path) = @path.join(path).directory?
  end
end
