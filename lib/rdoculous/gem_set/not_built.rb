# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later
#++

module RDoculous
  class GemSet
    class NotBuilt < Data.define(:job, :reason)
      def built? = false

      def to_s = "couldn't build #{job.name}"

      def lines = ["#{job.name}:", *reason.lines(chomp: true)]

      def entries(output) = job.site.in(output).entries(job.name)

      def clear = job.site.clear

      def count(_console) = nil
    end
  end
end
