# frozen_string_literal: true

module RDoculous
  class Reference
    def initialize(look:, version:, err: $stderr)
      @run = Run.new(look:)
      @parts = Parts.of(version, look)
      @version = version
      @publication = Publication.new(version:, err:)
    end

    def write(site)
      stores(site).map { @publication.publish(it, site) }
    ensure
      GitHubMarkdown::Choice::MARKDOWN.forget
    end

    private def stores(site)
      store = render(@parts.docs, site)
      [store, *@parts.beside_docs(store).map { render(it, site) }]
    end

    private def render(part, site) = @run.render(part, Pathname(site).join(@version.folder))
  end
end
