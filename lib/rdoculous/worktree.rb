# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later
#++

require "tmpdir"

module RDoculous
  class Worktree < Data.define(:folder, :contents)
    def self.holding(contents) = Dir.mktmpdir { yield new(folder: RealFolder.of(it), contents:).write }

    def write = tap { contents.each { |path, bytes| put(path, bytes) } }

    def documented(options) = RDocFiles.new(folder:, options:).to_a & contents.keys

    private def put(path, bytes)
      Copy.new(folder.path).write({ path => bytes })
    rescue Errno::EEXIST, Errno::EILSEQ, Errno::EINVAL, Errno::ENAMETOOLONG, Errno::ENOENT, Errno::ENOTDIR
      # The disk can't have a file of that name, or not beside another, so a
      # checkout doesn't have it either.
    end
  end
end
