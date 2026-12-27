# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later
#++

module RDoculous
  class Report < Data.define(:version, :console)
    def left_out(added) = added.left_out.each { console.say "#{version.label}: #{it}" }

    # Nobody can document what a release left without a comment.
    def counts(rdoc) = (console.end_with("\n#{rdoc.stats.summary}") unless version.released?)
  end
end
