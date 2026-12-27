# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later
#++

module RDoculous
  class Move < Data.define(:from, :into)
    def run = Dir.children(from).each { beneath(it).place }

    protected def place = folders? ? run : File.rename(from, into)

    private def beneath(name) = with(from: File.join(from, name), into: File.join(into, name))

    private def folders?
      # A link can lead out of the output folder.
      [from, into].all? { File.directory?(it) && !File.symlink?(it) }
    end
  end
end
