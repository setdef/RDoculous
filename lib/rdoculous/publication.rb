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
      files = added.files
      Copy.new(folder.to_s).write(files)
      added.notes(store, files)
    end

    private def additions(store) = Additions.new(run: look.pages(store), version:, look:)
  end
end
