# frozen_string_literal: true

module RDoculous
  class Additions < Data.define(:run, :version, :look)
    def files = markdown.files.merge(linked)

    def left_out = [*unparsed, *markdown.left_out]

    def page_files = markdown.page_files

    private def linked = version.copies(run.linked_files)

    private def unparsed = run.store.left_out_files.map { |file, reason| "leaving out #{file}, which RDoc can't parse: #{reason}" }

    private def markdown = MarkdownFiles::Delivery.new(run:, version:, look:)
  end
end
