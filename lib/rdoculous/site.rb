# frozen_string_literal: true

module RDoculous
  class Site
    def initialize(project:, output:, err:)
      @project = project
      @output = OutputFolder.new(output)
      @err = err
    end

    def build
      @output.replace { write(it) }
      @err.puts "rdoculous: wrote the site to #{@output}"
    end

    private def write(folder)
      switcher = Switcher.of(@project)
      write_versions(folder, switcher)
      index(switcher).write(folder)
      check(folder)
    end

    private def index(switcher) = Index.new(name: @project.name, switcher:, style_sheets: @project.style_sheets)

    private def check(folder) = (Pages.new(folder).check_links if @project.check_links?)

    private def write_versions(folder, switcher) = switcher.versions.each { write_version(folder, it, switcher) }

    private def write_version(folder, version, switcher)
      @err.puts "rdoculous: building #{version.label}"
      reference(version, switcher).write(folder)
    end

    private def reference(version, switcher) = Reference.new(look: look(switcher.showing(version)), version:, err: @err)

    private def look(switcher) = Theme::Look.new(name: @project.name, switcher:, style_sheets: @project.style_sheets, examples: @project.examples)
  end
end
