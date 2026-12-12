# frozen_string_literal: true

require "commonmarker"

module RDoculous
  class GitHubMarkdown < Data.define(:sanitizer)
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

    def document(text) = Document.new(CONVERTER.parse(text), self)

    def html(root) = sanitizer.clean(CONVERTER.to_html(root))
  end
end
