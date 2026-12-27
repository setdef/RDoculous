# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: MIT-0
#++

module RDoculous
  class MergedNames
    def self.of(path) = new(DiskFolder.new(path))

    def initialize(disk)
      @disk = disk
      @names = NamesOnDisk.new(disk)
    end

    def among(paths) = with_folders(paths).filter_map { merge(it) }.uniq

    private def with_folders(paths) = paths.flat_map { descent(it) }.uniq

    private def descent(path) = Pathname(path).descend.map(&:to_s)

    private def merge(path)
      other = @names.in_place_of(path)
      kind(path).new(names: [other, path].sort) if other
    end

    private def kind(path) = @disk.folder?(path) ? FolderMerge : FileMerge
  end
end
