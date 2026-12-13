# frozen_string_literal: true

require "tmpdir"

module RDoculous
  class Site
    def initialize(project:, output:, err:)
      @project = project
      @output = OutputFolder.new(output)
      @err = err
    end

    def build
      Dir.mktmpdir { |sheets| @output.replace { write(it, sheets) } }
      @err.puts "rdoculous: wrote the site to #{@output}"
    end

    private def write(folder, sheets)
      look = look_with(sheets)
      notes = write_versions(folder, look)
      beside_versions(look).each { it.write(folder) }
      check(folder, notes)
    end

    private def beside_versions(look) = [*latest, Index.of(look), Libraries.new]

    private def latest = [@project.latest].compact.map { LatestFolder.new(it) }

    private def look_with(sheets) = Theme::Look.new(name: @project.name, switcher: Switcher.of(@project), style_sheets: @project.style_sheets(sheets), examples: @project.examples, sidebar: @project.sidebar)

    private def check(folder, notes) = (Pages.new(folder, notes).check_links if @project.check_links?)

    private def write_versions(folder, look) = look.versions.flat_map { write_version(folder, it, look) }

    private def write_version(folder, version, look)
      @err.puts "rdoculous: building #{version.label}"
      reference(version, look).write(folder)
    end

    private def reference(version, look) = Reference.new(look: look.showing(version), version:, err: @err)
  end
end
