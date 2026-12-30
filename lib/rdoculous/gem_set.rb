# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later
#++

module RDoculous
  class GemSet < Data.define(:checkout, :file)
    def self.in(checkout, file) = (new(checkout:, file:) if Block.new(layer: file.layer).any?)

    def covers?(folder) = block.cover?(folder)

    def checked = tap { Complaints.new(set: self, members:).stop }

    def complaints = file.mistakes

    def members = Members.new(all: folders.gems.map { member(it) })

    def member(folder) = Member.at(self, GemFolder.new(path: folder))

    def root = checkout.root

    def block = Block.new(layer: file.layer)

    def outside = Outside.new(layer: file.layer)

    def folders = Folders.new(root:, patterns: block.patterns)
  end
end
