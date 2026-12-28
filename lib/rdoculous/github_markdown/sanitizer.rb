# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: MIT-0
#++

module RDoculous
  class GitHubMarkdown
    class Sanitizer
      FILTERS = [Classes.new, *Screen.all, Clobbering.new, Screen.new(Note::SELECTOR, Note)].freeze

      def initialize(allowlist = Allowlist::CONFIG, filters: FILTERS) = @steps = [
        HTMLPipeline.new(sanitization_config: nil, node_filters: [RelativeUrls.new(allowlist)]),
        HTMLPipeline.new(sanitization_config: allowlist, node_filters: filters),
        ]

      def clean(html, **context)
        cleaned = @steps.reduce(html) { |text, step| step.to_html(text, context:) }

        # selma reads what follows an <svg> or a <math> as text where a browser
        # reads tags, once selma has removed the <svg>. When a cleaning removes
        # nothing, the two read the same HTML.
        (cleaned == html) ? html : clean(cleaned, **context)
      end
    end
  end
end
