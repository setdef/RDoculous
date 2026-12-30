# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: MIT-0
#++

module RDoculous
  class LinkCheck < Data.define(:links, :pages)
    def self.of(folder, notes) = new(links: notes.flat_map(&:links), pages: Pages.new(folder, notes))

    def run
      lines = broken
      raise Error, lines.join("\n") unless lines.empty?
    end

    def broken = Link.ordered(leading_nowhere).map(&:to_s)

    private def leading_nowhere = links.reject { it.leads_within?(pages) }
  end
end
