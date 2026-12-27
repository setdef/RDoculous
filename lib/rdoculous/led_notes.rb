# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later
#++

module RDoculous
  class LedNotes < Data.define(:notes, :files, :version_paths)
    def self.of(store, files, version_paths) = new(notes: store.page_notes.anchor_all(ClassPageAnchors.new(store).to_h), files:, version_paths:)

    def folder = version_paths.folder

    def links = notes.links.map { it.in(folder) }

    def lookalikes = notes.lookalikes.map { it.in(folder) }

    def anchors = notes.anchors.transform_keys { folder.join(it) }
  end
end
