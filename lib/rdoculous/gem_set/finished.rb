# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later
#++

module RDoculous
  class GemSet
    class Finished < Data.define(:task)
      def messages = task.folder.lines.map { "#{task.name}: #{it.delete_prefix(Console::PREFIX)}" }

      def outcome = result[:error]&.then { NotBuilt.new(job:, reason: it) } || built

      private def built = Built.new(job:, counts: result.fetch(:counts))

      private def job = task.job

      private def result = task.folder.report.read
    end
  end
end
