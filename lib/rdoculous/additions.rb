# frozen_string_literal: true

module RDoculous
  class Additions < Data.define(:run, :version)
    def files
      # A link to the path leads to the project's file, so that file keeps it.
      linked.merge(markdown.files) { |_path, project, _page| project }
    end

    def left_out = [*unparsed, *markdown.left_out]

    private def linked = version.copies(run.linked_files)

    private def unparsed = run.store.left_out_files.map { |file, reason| "leaving out #{file}, which RDoc can't parse: #{reason}" }

    private def markdown = MarkdownFiles::Delivery.new(run:, version:)
  end
end
