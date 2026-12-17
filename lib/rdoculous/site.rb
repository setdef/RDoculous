# frozen_string_literal: true

require "tmpdir"

module RDoculous
  class Site
    def initialize(project:, output:, err:, built_sites:)
      @project = project
      @output = OutputFolder.new(output, built_sites)
      @err = err
    end

    def build
      Dir.mktmpdir { |sheets| @output.replace { write(it, sheets) } }
      @err.puts "rdoculous: wrote the site to #{@output}"
    end

    private def write(folder, sheets)
      look = Theme::Look.of(@project, sheets)
      check(folder, assembly(folder, look).write)
    end

    private def assembly(folder, look) = Assembly.new(folder:, versions: look.versions.map { announced(it, look) }, others: beside_versions(look))

    private def beside_versions(look) = [*LatestFolder.parts(@project.latest, look:, folder: @project.latest_folder), *@project.front_pages(look), Libraries.new, *look.beside_versions]

    private def check(folder, notes) = (Pages.new(folder, notes).check_links if @project.check_links?)

    private def announced(version, look) = Announced.new(reference: Reference.new(look:, version:, err: @err), label: version.label, err: @err)
  end
end
