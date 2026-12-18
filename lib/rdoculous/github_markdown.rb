# frozen_string_literal: true

require "commonmarker"

module RDoculous
  class GitHubMarkdown < Data.define(:sanitizer)
    # The features GitHub documents for a repository's Markdown files
    # (github/docs, content/get-started/writing-on-github/). Raw HTML passes
    # through unsafe, so that <details> and <picture> render, and the
    # sanitizer cleans the whole page afterward. Each heading's id and its
    # anchor's link carry ID_PREFIX.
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
      render: { github_pre_lang: true, gfm_quirks: true, unsafe: true },
    }.freeze

    CONVERTER = Commonmarker.new(options: OPTIONS)

    def document(text, file:) = parsed(GitHubMarkdown.unicode(text), Origin.new(markdown: self, file:))

    private def parsed(text, origin) = Document.new(rewritten(CONVERTER.parse(text)), origin)

    private def rewritten(root) = root.tap { FrontMatter.show(it) }.tap { CodeBlock.highlight(it) }

    def self.unicode(text) = String.new(text, encoding: Encoding::UTF_8).scrub

    def html(root, page:) = sanitizer.clean(CONVERTER.to_html(root), page:)
  end
end
