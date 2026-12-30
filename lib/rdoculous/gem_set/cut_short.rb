# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later
#++

module RDoculous
  class GemSet
    class CutShort < Data.define(:task, :status)
      # They are the reason.
      def messages = []

      def outcome = NotBuilt.new(job: task.job, reason:)

      private def reason = [*task.folder.lines, "its build ended early (#{status})"].join("\n")
    end
  end
end
