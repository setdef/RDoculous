# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later
#++

module RDoculous
  module MarkdownFiles
    class Clashes < Data.define(:run, :version)
      def pages = by_file.slice(*copied).values.to_set

      private def copied = version.copies(linked).keys

      private def linked
        # The run notes these as it writes its pages, so the list is complete
        # only after the last one.
        by_file.keys & run.linked_files
      end

      private def by_file = run.paths.to_h { [Counterpart.path(it), it] }
    end
  end
end
