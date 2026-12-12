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
      # html-pipeline's list is the nearest public one to GitHub's, which no
      # public source gives. RDoculous sanitizes the whole page after
      # commonmarker writes it, so the list also has to allow what commonmarker
      # writes for alerts, footnotes, math, task lists, and heading anchors.
      DEFAULT = HTMLPipeline::SanitizationFilter::DEFAULT_CONFIG

      ELEMENTS = %w[input section].freeze

      ATTRIBUTES = {
        "a" => %w[class data-heading-content data-footnote-ref data-footnote-backref data-footnote-backref-idx],
        "sup" => %w[class],
        "section" => %w[class data-footnotes],
        "div" => %w[class data-math-style],
        "p" => %w[class],
        "span" => %w[class data-math-style],
        "code" => %w[data-math-style],
        "pre" => %w[data-math-style],
      }.freeze

      # The classes commonmarker writes, and the ones that color a block of
      # Ruby, the only ones a page keeps: a class in a project's raw HTML
      # would restyle the page with the theme's rules.
      CLASSES = {
        "a" => %w[anchor footnote-backref],
        "sup" => %w[footnote-ref],
        "section" => %w[footnotes],
        "div" => %w[markdown-alert markdown-alert-note markdown-alert-tip markdown-alert-important markdown-alert-warning markdown-alert-caution],
        "p" => %w[markdown-alert-title],
        "span" => %w[ruby-constant ruby-keyword ruby-ivar ruby-operator ruby-identifier ruby-comment ruby-regexp ruby-value ruby-string],
      }.freeze

      CONFIG = Selma::Sanitizer::Config.merge(
        DEFAULT,
        elements: [*DEFAULT[:elements], *ELEMENTS],
        attributes: ATTRIBUTES.to_h { |element, names| [element, [*DEFAULT[:attributes][element], *names]] }
      )
    end
  end
end
