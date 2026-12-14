# frozen_string_literal: true

module RDoculous
  class Reference
    def initialize(look:, version:, err: $stderr)
      @look = look
      @run = Run.new(look:)
      @version = version
      @publication = Publication.new(version:, err:)
    end

    def write(site)
      folder = Pathname(site).join(@version.folder)
      [@publication.publish(@run.render(docs, folder), folder)]
    ensure
      GitHubMarkdown::Choice::MARKDOWN.forget
    end

    private def docs = Docs.of(@version, @version.files, @look)
  end
end
