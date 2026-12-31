# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: MIT-0
#++

require "html_pipeline"
# html-pipeline 3.2.4's NodeFilter assigns a variable it never reads, and the
# tests fail on Ruby's warning about it.
original, $VERBOSE = $VERBOSE, nil
require "html_pipeline/node_filter"
$VERBOSE = original

module RDoculous
  class GitHubMarkdown
    module Allowlist
      DEFAULT = HTMLPipeline::SanitizationFilter::DEFAULT_CONFIG

      # html-pipeline's list lacks what commonmarker writes for alerts,
      # footnotes, math, task lists, and headings' anchors, and the player of a
      # video.
      ELEMENTS = %w[input section video].freeze

      ATTRIBUTES = {
        "ul" => %w[class],
        "ol" => %w[class],
        "li" => %w[class],
        "input" => %w[class],
        "a" => %w[class data-heading-content data-footnote-ref data-footnote-backref data-footnote-backref-idx],
        "sup" => %w[class],
        "section" => %w[class data-footnotes],
        "div" => %w[class data-math-style],
        "p" => %w[class],
        "span" => %w[class data-math-style],
        "code" => %w[data-math-style],
        "pre" => %w[class data-math-style],
        "video" => %w[src controls muted],
      }.freeze

      CLASSES = {
        "pre" => [Colors::SCOPE],
        "ul" => %w[contains-task-list],
        "ol" => %w[contains-task-list],
        "li" => %w[task-list-item],
        "input" => %w[task-list-item-checkbox],
        "a" => ["anchor", "footnote-backref", RDocAnchor::CLASS],
        "sup" => %w[footnote-ref],
        "section" => %w[footnotes],
        "div" => %w[markdown-alert markdown-alert-note markdown-alert-tip markdown-alert-important markdown-alert-warning markdown-alert-caution],
        "p" => %w[markdown-alert-title],
        "span" => [*Colors::RUBY, Colors::SCOPE],
      }.freeze

      # selma removes a video's source, a srcset that starts with a URL of
      # another host, and an alt with a web address in it, unless the list has a
      # protocol for it. An alt is a text, so it has :all, with which selma keeps
      # it whatever it says.
      CONFIG = Selma::Sanitizer::Config.merge(
        DEFAULT,
        elements: [*DEFAULT[:elements], *ELEMENTS],
        attributes: ATTRIBUTES.to_h { |element, names| [element, [*DEFAULT[:attributes][element], *names]] },
        protocols: { "img" => { "alt" => :all }, "video" => { "src" => ["https"] }, "source" => { "srcset" => ["http", "https", :relative] } }
      )
    end
  end
end
