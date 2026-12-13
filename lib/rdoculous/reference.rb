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
      stores(folder).map { @publication.publish(it, folder) }
    ensure
      GitHubMarkdown::Choice::MARKDOWN.forget
    end

    private def stores(folder)
      files = @version.files
      docs = @run.render(docs(files), folder)
      [docs] + examples(viewer(files, docs), folder)
    end

    private def docs(files) = Docs.of(@version, files, @look)

    private def viewer(files, docs) = ExampleViewer.of(@version, files, ClassPages.new(docs))

    private def examples(viewer, folder) = viewer.empty? ? [] : [@run.render(viewer, folder)]
  end
end
