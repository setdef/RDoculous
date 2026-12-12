# frozen_string_literal: true

require "commonmarker"

module RDoculous
  class GitHubMarkdown < Data.define(:sanitizer, :documents)
    # The features GitHub documents for a repository's Markdown files
    # (github/docs, content/get-started/writing-on-github/). Raw HTML passes
    # through unsafe, so that <details> and <picture> render, and the
    # sanitizer cleans the whole page afterward. An empty prefix gives each
    # heading the id that a link to it from another file names.
    OPTIONS = {
      extension: {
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
        header_ids: "",
      },
      render: { github_pre_lang: true, gfm_quirks: true, unsafe: true },
    }.freeze

    CONVERTER = Commonmarker.new(options: OPTIONS)

    def initialize(sanitizer:, documents: {}) = super

    def document(text) = GitHubMarkdown.unicode(text).then { documents[it] ||= Document.new(CONVERTER.parse(it), self) }

    def self.unicode(text) = String.new(text, encoding: Encoding::UTF_8).scrub

    def html(root) = sanitizer.clean(CONVERTER.to_html(root))
  end
end
