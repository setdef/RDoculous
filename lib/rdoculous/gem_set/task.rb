# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later
#++

module RDoculous
  class GemSet
    class Task < Data.define(:job, :folder)
      def self.all(jobs, work) = jobs.each_with_index.map { |job, number| new(job:, folder: WorkFolder.in(work, number)) }

      def name = job.name

      def start
        folder.job.write(job.values)
        WorkerProcess.start(folder)
      end

      def ending(status) = folder.report.exist? ? Finished.new(task: self) : CutShort.new(task: self, status:)
    end
  end
end
