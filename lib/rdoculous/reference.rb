# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later
#++

module RDoculous
  class Reference
    def initialize(look:, version:, console: NoConsole::NONE, folder: version.folder)
      @look = look.showing(version, folder)
      report = Report.new(version:, console:)
      @run = Run.new(look: @look, report:)
      @version = version
      @publication = Publication.new(version:, report:, look: @look)
    end

    def folder = @look.folder

    def write(site)
      # Returns the notes alone, since the run's store holds every page parsed,
      # and a build has many versions.
      into = folder.in(site)
      @publication.publish(@run.render(docs, into), into)
    end

    private def docs = Docs.of(@version, @version.files, @look)
  end
end
