# frozen_string_literal: true

module RDoculous
  class Reference
    def initialize(look:, version:, err: $stderr, folder: version.folder)
      @look = look.showing(version, folder)
      @run = Run.new(look: @look)
      @version = version
      @publication = Publication.new(version:, err:, sidebar: look.sidebar)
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
