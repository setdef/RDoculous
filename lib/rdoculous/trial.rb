# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later
#++

require "rdoc/rdoc"

module RDoculous
  class Trial < RDoc::RDoc
    # The build of the version prints RDoc's warnings.
    def self.documents?(version) = Silence.during { Worktree.of(version) { new(Docs.new(version:).options, it).documents? } }

    def initialize(options, folder)
      super()
      @options = RDocOpt.parse(options, ["--quiet", "--root", folder, folder]).finish
      @store = RDoc::Store.new(options)
    end

    # A file that RDoc can't parse is in what it returns, but not in its store.
    def documents? = parse_files(options.files).intersect?(store.all_files)
  end
end
