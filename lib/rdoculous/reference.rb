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
      into = folder.in(site)
      @publication.publish(@run.render(docs, into), into)
    end

    private def docs = Docs.of(@version, @version.files, @look)
  end
end
