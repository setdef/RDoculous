# frozen_string_literal: true

module RDoculous
  class Additions < Data.define(:run, :version)
    # The project's files come first, since Copy never replaces a file, and
    # each keeps its path from a page's Markdown file, so that a link to it
    # leads to it.
    def files = linked.merge(markdown.files) { |_path, project, _page| project }

    def left_out = [*unparsed, *markdown.left_out]

    private def linked = version.copies(run.linked_files)

    private def unparsed = run.store.left_out_files.map { |file, reason| "leaving out #{file}, which RDoc can't parse: #{reason}" }

    private def markdown = MarkdownFiles::Delivery.new(run:, version:)
  end
end
