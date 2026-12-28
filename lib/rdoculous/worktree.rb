# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later
#++

require "tmpdir"

module RDoculous
  class Worktree < Data.define(:folder)
    def self.of(version, &) = Dir.mktmpdir { new(folder: RealFolder.of(it).path).holding(version, &) }

    def holding(version)
      write(version)
      # RDoc finds the files that its options give from the current folder.
      Dir.chdir(folder) { yield folder }
    end

    # The files of a large version, all at once, would take hundreds of megabytes
    # of memory.
    private def write(version) = version.listed.each_slice(500) { add(version.read(it)) }

    private def add(files) = files.each { |path, bytes| put(path, bytes) }

    private def put(path, bytes)
      Copy.new(folder).write({ path => bytes })
    rescue Errno::EEXIST, Errno::EILSEQ, Errno::EINVAL, Errno::ENAMETOOLONG, Errno::ENOENT, Errno::ENOTDIR
      # The disk can't have a file of that name, or not beside another, so a
      # checkout doesn't have it either.
    end
  end
end
