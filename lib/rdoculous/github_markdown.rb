# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: MIT-0
#++

require "commonmarker"

module RDoculous
  class GitHubMarkdown < Data.define(:sanitizer)
    ID_PREFIX = "user-content-"

    OPTIONS = {
      extension: {
        front_matter_delimiter: FrontMatter::DELIMITER,
        strikethrough: true,
        table: true,
        autolink: true,
        tasklist: true,
        footnotes: true,
        shortcodes: true,
        alerts: true,
        math_dollars: true,
        math_code: true,
        math_dollars_block: true,
        header_ids: ID_PREFIX,
        header_id_prefix_in_href: true,
      },
      # The sanitizer cleans the raw HTML that unsafe lets through. CSS has no
      # selector for the text before a checkbox, so each theme selects a task's
      # box by the class that GitHub gives it, and not by its place in the item.
      render: { github_pre_lang: true, gfm_quirks: true, tasklist_classes: true, unsafe: true },
    }.freeze

    CONVERTER = Commonmarker.new(options: OPTIONS)

    def document(text, file:) = Document.new(GitHubMarkdown.unicode(text), Origin.new(markdown: self, file:))

    def self.unicode(text) = String.new(text, encoding: Encoding::UTF_8).scrub

    def html(root) = Enclosure.around(sanitizer.clean(CONVERTER.to_html(root)))
  end
end
