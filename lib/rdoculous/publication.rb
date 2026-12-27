# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later
#++

module RDoculous
  class Publication < Data.define(:version, :report, :look)
    def publish(store, folder)
      added = additions(store)
      report.left_out(added)
      Copy.new(folder.to_s).write(added.files)
      notes(store, added)
    end

    private def additions(store) = Additions.new(run: look.pages(store), version:, look:)

    private def notes(store, added) = LedNotes.of(store, version.folder, added.page_files)
  end
end
