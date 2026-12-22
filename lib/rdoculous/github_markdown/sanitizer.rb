# frozen_string_literal: true

module RDoculous
  class GitHubMarkdown
    class Sanitizer
      def initialize(allowlist = Allowlist::CONFIG)
        @relative = HTMLPipeline.new(sanitization_config: nil, node_filters: [RelativeUrls.new(allowlist)])
        @pipeline = HTMLPipeline.new(sanitization_config: allowlist, node_filters: [*RootedUrls.all(allowlist), Classes.new, *Screen.all, Clobbering.new])
      end

      def clean(html, page:) = @pipeline.call(@relative.call(html).fetch(:output), context: { page: }).fetch(:output)
    end
  end
end
