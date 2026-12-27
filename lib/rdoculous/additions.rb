# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later
#++

module RDoculous
  class Additions < Data.define(:run, :version, :look)
    def files = markdown.files.merge(linked)

    def left_out = [*version.rdoc_options.left_out, *unparsed, *markdown.left_out]

    def page_files = markdown.page_files

    private def linked = version.copies(run.linked_files)

    private def unparsed = run.store.left_out_files.map { |file, reason| "leaving out #{file}, which RDoc can't parse: #{reason}" }

    private def markdown = MarkdownFiles::Delivery.new(run:, version:, look:)
  end
end
