# frozen_string_literal: true

module RDoculous
  class Reference
    def initialize(look:, version:, err: $stderr)
      @look = look.showing(version)
      @run = Run.new(look: @look)
      @version = version
      @publication = Publication.new(version:, err:)
    end

    def write(site)
      folder = @version.folder.in(site)
      @publication.publish(@run.render(docs, folder), folder)
    end

    private def docs = Docs.of(@version, @version.files, @look)
  end
end
