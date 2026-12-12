# frozen_string_literal: true

module RDoculous
  class GitHubMarkdown
    class RelativeUrls < HTMLPipeline::NodeFilter
      # A URL with neither a scheme, a slash, nor a fragment, which selma
      # 0.5.4 takes for one with a scheme it doesn't know, and removes, as
      # it would chart.png, though it leads from the page. A query alone
      # leads to the page itself, and ./ would lead it to the folder.
      BARE = %r{\A[^:/#?][^:/#]*\z}

      def initialize(protocols = Allowlist::DEFAULT[:protocols])
        super()
        @attributes = protocols.transform_values(&:keys)
      end

      def selector = Selma::Selector.new(match_element: @attributes.flat_map { |element, names| names.map { "#{element}[#{it}]" } }.join(", "))

      def handle_element(element) = @attributes.fetch(element.tag_name).each { RelativeUrls.lead(element, it) }

      def self.lead(element, name)
        url = element[name].to_s
        element[name] = "./#{url}" if BARE.match?(url)
      end
    end
  end
end
