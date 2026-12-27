# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later
#++

require "tmpdir"

module RDoculous
  class Site
    def initialize(project:, output:, console:)
      @project = project
      @output = OutputFolder.new(output)
      @console = console
    end

    def build
      report_left_out
      Dir.mktmpdir { |sheets| @output.write { write(it, sheets) } }.report_to(@console)
      @console.say "wrote the site to #{@output}"
    end

    private def report_left_out = @project.left_out.each { @console.say "leaving out #{it}" }

    private def write(folder, sheets)
      look = Theme::Look.of(@project, sheets)
      review(folder, assembly(folder, look).write)
    end

    private def assembly(folder, look) = Assembly.new(folder:, versions: VersionDocs.new(look:, console: @console), others: BesideVersions.new(project: @project, look:).to_a)

    private def review(folder, notes)
      check(folder, notes)
      MergeReport.of(folder, notes).report_to(@console)
    end

    private def check(folder, notes) = (LinkCheck.of(folder, notes).run(@console) if @project.check_links?)
  end
end
