# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: MIT-0
#++

module RDoculous
  class MergeReport < Data.define(:found)
    def self.of(site, notes) = new(found: notes.flat_map { it.version_paths.merge_lines(site) })

    def report_to(console) = messages.each { console.say(it) }

    private def messages = lines.group_by(&:heading).map { |heading, same| [heading, *same].join("\n  ") }

    private def lines = MergeLine.gather(found).sort_by(&:order)
  end
end
