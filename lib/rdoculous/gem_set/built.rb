# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later
#++

module RDoculous
  class GemSet
    class Built < Data.define(:job, :counts)
      def built? = true

      def lines = []

      def to_s = "built #{job.name}"

      def entries(_output) = job.site.entries(job.name)

      def clear = nil

      # RDoc counts nothing for a site without trunk's docs.
      def count(console) = (console.end_with("\n#{job.name}#{counts}") unless counts.empty?)
    end
  end
end
