# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later
#++

require "fileutils"

module RDoculous
  module VersionRun
    # The settings add to RDoc's choice, and take from it. What they add can have a
    # name that the disk can't have, so that the folder lacks it.
    def gather_files(files) = @options.part.choose(super.map { relative_path_for(it) }, @options).select { File.exist?(it) }

    # RDoc passes over a file that isn't text.
    def parse_file(filename) = super.tap { @store.leave_page_out(filename) if !it && @options.part.listing?(filename) }

    # RDoc has read the files by now, and copies those of static_path next.
    def generate
      FileUtils.rm_f(@options.part.excluded)
      super
    end
  end
end
