# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later
#++

module RDoculous
  class Tree < Data.define(:ids)
    def self.listed(lines) = of(lines.map { TreeEntry.parse(it) }.select(&:plain?))

    def self.of(entries) = new(entries.to_h { [it.path, it.id] })

    def paths = ids.keys

    def slice(paths) = with(ids: ids.slice(*paths))

    def read(git) = paths.zip(git.blobs(ids.values)).to_h
  end
end
