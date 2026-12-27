# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later
#++

module RDoculous
  class NameChanges < Data.define(:folder, :on_disk, :paths)
    # A pattern in US-ASCII gives paths in the encoding of the computer's locale, as
    # those from the command line have. In another, they wouldn't join.
    EVERYTHING = "**/*".encode(Encoding::US_ASCII).freeze

    def self.of(site, folder)
      on_disk = NamesOnDisk.new(DiskFolder.new(folder, encoding: nil))
      new(folder:, on_disk:, paths: Dir.glob(EVERYTHING, File::FNM_DOTMATCH, base: site))
    end

    def make(patience)
      shared = patience.shared
      needed.reject { it.make(shared) }
    end

    private def needed = paths.filter_map { change_to(it) }

    private def change_to(path) = on_disk.in_place_of(path)&.then { NameChange.new(folder:, old: it, new: path) }
  end
end
