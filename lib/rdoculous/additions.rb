# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later
#++

module RDoculous
  class Additions < Data.define(:run, :version, :look)
    def files = markdown.files.merge(linked)

    def left_out = [*version.rdoc_options.left_out, *run.left_out, *markdown.left_out]

    def notes(store, files) = LedNotes.of(store, markdown.page_files, version_paths(files))

    private def version_paths(files) = VersionPaths.of(version, run.paths, files.keys)

    private def linked = version.copies(run.linked_files)

    private def markdown = MarkdownFiles::Delivery.new(run:, version:, look:)
  end
end
