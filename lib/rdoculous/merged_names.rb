# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: MIT-0
#++

module RDoculous
  class MergedNames
    def self.of(path) = new(DiskFolder.new(path))

    def initialize(folder)
      @folder = folder
      @entries = {}
    end

    def among(paths) = with_folders(paths).filter_map { merge(it) }.uniq

    private def with_folders(paths) = paths.flat_map { descent(it) }.uniq

    private def descent(path) = Pathname(path).descend.map(&:to_s)

    private def merge(path)
      other = other_name(path)
      kind(path).new(names: [other, path].sort) if other
    end

    private def other_name(path)
      entries = entries_beside(path)
      # The disk is asked, not a rule about letters, since disks differ in the
      # names that they take for one.
      entries.find { @folder.one?(it, path) } unless entries.include?(path)
    end

    private def entries_beside(path)
      parent = Pathname(path).dirname
      # A site has thousands of files in a folder, so each folder is listed once.
      @entries[parent] ||= listing(parent)
    end

    private def listing(parent) = @folder.names(parent.to_s).to_set { (parent + it).to_s }

    private def kind(path) = @folder.folder?(path) ? FolderMerge : FileMerge
  end
end
