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
      stores(site).each { @publication.publish(it, site) }
    ensure
      GitHubMarkdown::Choice::MARKDOWN.forget
    end

    private def stores(site)
      files = @version.files
      docs = render(docs(files), site)
      [docs] + examples(viewer(files, docs), site)
    end

    private def docs(files) = Docs.of(@version, files, @look.examples)

    private def viewer(files, docs) = ExampleViewer.of(@version.label, files, ClassPages.new(docs))

    private def examples(viewer, site) = viewer.empty? ? [] : [render(viewer, site)]

    private def render(part, site) = @run.render(part, Pathname(site).join(@version.folder))
  end
end
