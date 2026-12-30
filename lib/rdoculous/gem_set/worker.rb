# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later
#++

require "stringio"

module RDoculous
  class GemSet
    class Worker < Data.define(:folder, :log)
      def run = folder.report.write(result(StringIO.new))

      private def result(out)
        build(Console.new(out:, err: log))
        { counts: out.string }
      rescue Error => error
        { error: error.message }
      end

      private def build(console)
        job.build(console)
        console.finish
      end

      private def job = Job.from(folder.job.read)
    end
  end
end
