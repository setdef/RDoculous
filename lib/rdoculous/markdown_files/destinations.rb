# frozen_string_literal: true

module RDoculous
  module MarkdownFiles
    class Destinations < Data.define(:pages, :sources)
      def self.of(version, pages) = new(pages:, sources: SourceLinks.new(hosting: version.hosting))

      def to(page) = from(LlmsTxt::PATH).of(PercentEscapes.write(page))

      def urls(paths) = paths.to_h { [it, to(it)] }

      def from(page) = Counterpart.new(page:, destinations: self)

      def page?(url) = url.leads_to?(pages)
    end
  end
end
