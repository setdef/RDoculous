# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later
#++

module RDoculous
  class GemSet
    class Candidate < Data.define(:checkout, :file)
      def set
        Error.stop(mistakes)
        GemSet.new(checkout:, file:) if patterns.any?
      end

      # A folder that may be a gem, built as a project by itself, could publish
      # what the set excludes.
      private def mistakes = patterns.all?(&:usable?) ? [] : file.mistakes

      private def patterns = file.layer.all("gems", 0).map { Patterns.of(it.strings) }
    end
  end
end
