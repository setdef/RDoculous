# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: MIT-0
#++

module RDoculous
  class GitHubMarkdown
    class Sanitizer
      FILTERS = [Classes.new, *Screen.all, Clobbering.new, Screen.new(Note::SELECTOR, Note)].freeze

      def initialize(allowlist = Allowlist::CONFIG, filters: FILTERS)
        @relative = HTMLPipeline.new(sanitization_config: nil, node_filters: [RelativeUrls.new(allowlist)])
        @pipeline = HTMLPipeline.new(sanitization_config: allowlist, node_filters: filters)
      end

      def clean(html, **context) = @pipeline.call(@relative.call(html).fetch(:output), context:).fetch(:output)
    end
  end
end
