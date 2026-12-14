# frozen_string_literal: true

module RDoculous
  class Reference
    def initialize(look:, version:, err: $stderr, folder: version.folder)
      @look = look.showing(version, folder)
      @run = Run.new(look: @look)
      @version = version
      @publication = Publication.new(version:, err:)
    end

    def write(site)
      folder = @look.folder.in(site)
      @publication.publish(@run.render(docs, folder), folder)
    end

    private def docs = Docs.of(@version, @version.files, @look)
  end
end
