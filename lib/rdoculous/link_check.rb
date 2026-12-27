# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: MIT-0
#++

module RDoculous
  class LinkCheck < Data.define(:links, :lookalikes, :pages)
    def self.of(folder, notes) = new(links: notes.flat_map(&:links), lookalikes: notes.flat_map(&:lookalikes), pages: Pages.new(folder, notes))

    def run(console)
      lines = broken
      raise Error, lines.join("\n") unless lines.empty?

      report_lookalikes(console)
    end

    def broken = Link.ordered(leading_nowhere(links)).map(&:to_s)

    private def report_lookalikes(console) = Lookalikes.new(all: leading_nowhere(lookalikes)).report_to(console)

    private def leading_nowhere(some) = some.reject { it.leads_within?(pages) }
  end
end
