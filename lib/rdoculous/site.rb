# frozen_string_literal: true

require "tmpdir"

module RDoculous
  class Site
    BESIDE_VERSIONS = [LatestFolder::NAME, Libraries::NAME].freeze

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
      look = Theme::Look.of(@project, sheets)
      notes = write_versions(folder, look)
      beside_versions(look).each { it.write(folder) }
      check(folder, notes)
    end

    private def beside_versions(look) = [LatestFolder.new(@project.latest, look:), *@project.front_pages(look), Libraries.new]

    # Copying into a folder that exists would nest the copy inside it.
    private def refuse_taken(folder)
      taken = BESIDE_VERSIONS.find { File.exist?(File.join(folder, it)) }
      raise Error, "the docs at the site's root have #{taken}, the path of the site's #{taken}/ folder" if taken
    end

    private def check(folder, notes) = (Pages.new(folder, notes).check_links if @project.check_links?)

    private def write_versions(folder, look) = look.versions.map { write_version(folder, it, look) }.tap { refuse_taken(folder) }

    private def write_version(folder, version, look)
      @err.puts "rdoculous: building #{version.label}"
      reference(version, look).write(folder)
    end

    private def reference(version, look) = Reference.new(look:, version:, err: @err)
  end
end
