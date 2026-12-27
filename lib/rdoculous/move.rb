# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later
#++

module RDoculous
  class Move < Data.define(:from, :into)
    def run = Dir.children(from).each { beneath(it).place }

    protected def place = folder? ? merge : into.receive(from)

    private def beneath(name) = with(from: File.join(from, name), into: into.beneath(name))

    private def folder? = File.lstat(from).directory?

    private def merge
      # Windows doesn't rename a folder while another program has a file in it
      # open, so each file moves alone.
      into.make_folder
      run
    end
  end
end
