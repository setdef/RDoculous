# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later
#++

module RDoculous
  class GemSet < Data.define(:checkout, :file)
    def gems? = block.any?

    def covers?(folder) = gems? && block.cover?(folder)

    def checked = tap { Complaints.new(set: self, members:).stop }

    def announced(console) = tap { Announcement.new(folders:).to(console) }

    def complaints = file.judgment.complaints

    def members = Members.new(all: folders.gems.map { member(it) })

    def member(folder) = Member.at(self, GemFolder.new(path: folder))

    def root = checkout.root

    def block = Block.new(layer: file.layer)

    def outside = Outside.new(layer: file.layer)

    def folders = Folders.new(root:, patterns: block.patterns)
  end
end
