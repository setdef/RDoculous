# frozen_string_literal: true

require "html_pipeline"
# html-pipeline 3.2.4's NodeFilter assigns a variable it never reads, and Ruby
# warns of that as it loads the file, which the tests fail on.
original, $VERBOSE = $VERBOSE, nil
require "html_pipeline/node_filter"
$VERBOSE = original

module RDoculous
  class GitHubMarkdown
    module Allowlist
      # The HTML that GitHub keeps in a repository's Markdown, as html-pipeline
      # lists it. GitHub adds what commonmarker writes for alerts, footnotes,
      # math, task lists, and heading anchors after it sanitizes, and RDoculous
      # sanitizes the whole page, so it allows that too.
      DEFAULT = HTMLPipeline::SanitizationFilter::DEFAULT_CONFIG

      ELEMENTS = %w[input section].freeze

      ATTRIBUTES = {
        "a" => %w[class data-heading-content data-footnote-ref data-footnote-backref data-footnote-backref-idx],
        "sup" => %w[class],
        "section" => %w[class data-footnotes],
        "div" => %w[class data-math-style],
        "p" => %w[class],
        "span" => %w[data-math-style],
        "code" => %w[data-math-style],
        "pre" => %w[data-math-style],
      }.freeze

      # The classes commonmarker writes, the only ones a page keeps: a class
      # in a project's raw HTML would restyle the page with the theme's rules.
      CLASSES = {
        "a" => %w[anchor footnote-backref],
        "sup" => %w[footnote-ref],
        "section" => %w[footnotes],
        "div" => %w[markdown-alert markdown-alert-note markdown-alert-tip markdown-alert-important markdown-alert-warning markdown-alert-caution],
        "p" => %w[markdown-alert-title],
      }.freeze

      CONFIG = Selma::Sanitizer::Config.merge(
        DEFAULT,
        elements: [*DEFAULT[:elements], *ELEMENTS],
        attributes: ATTRIBUTES.to_h { |element, names| [element, [*DEFAULT[:attributes][element], *names]] }
      )
    end
  end
end
