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

    def one?(path, other) = File.identical?(@path.join(path), @path.join(other))

    def folder?(path) = @path.join(path).directory?
  end
end
