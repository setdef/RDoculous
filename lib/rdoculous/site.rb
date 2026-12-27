# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later
#++

require "tmpdir"

module RDoculous
  class Site
    def initialize(project:, output:, err:)
      @project = project
      @output = OutputFolder.new(output)
      @err = err
    end

    def build
      report_left_out
      Dir.mktmpdir { |sheets| @output.write { write(it, sheets) } }
      @err.puts "rdoculous: wrote the site to #{@output}"
    end

    private def report_left_out = @project.left_out.each { @err.puts "rdoculous: leaving out #{it}, whose commit doesn't have the project's folder" }

    private def write(folder, sheets)
      look = Theme::Look.of(@project, sheets)
      check(folder, assembly(folder, look).write)
    end

    private def assembly(folder, look) = Assembly.new(folder:, versions: VersionDocs.new(look:, err: @err), others: beside_versions(look))

    private def beside_versions(look) = [*LatestFolder.parts(@project.latest, look:, folder: @project.latest_folder), *@project.front_pages(look), Libraries.new, *look.beside_versions]

    private def check(folder, notes) = (Pages.new(folder, notes).check_links if @project.check_links?)
  end
end
