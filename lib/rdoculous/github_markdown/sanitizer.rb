# frozen_string_literal: true

module RDoculous
  class GitHubMarkdown
    class Sanitizer
      def initialize
        @relative = HTMLPipeline.new(sanitization_config: nil, node_filters: [RelativeUrls.new])
        @pipeline = HTMLPipeline.new(sanitization_config: Allowlist::CONFIG, node_filters: [*RootedUrls.all, Classes.new, Inputs.new, Clobbering.new])
      end

      def clean(html, page:) = @pipeline.call(@relative.call(html).fetch(:output), context: { page: }).fetch(:output)
    end
  end
end
