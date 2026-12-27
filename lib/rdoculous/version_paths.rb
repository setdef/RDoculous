# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: MIT-0
#++

module RDoculous
  class VersionPaths < Data.define(:label, :folder, :paths)
    def self.of(version, pages, files) = new(label: version.label, folder: version.folder, paths: names(pages, files))

    # A page's Markdown file has its page's name, so only the page counts.
    private_class_method def self.names(pages, files) = pages.to_a | (files - pages.map { MarkdownFiles::Counterpart.path(it) })

    def merge_lines(site) = merges(site).map { MergeLine.new(merge: it, labels: [label]) }

    private def merges(site) = MergedNames.of(folder.in(site)).among(paths)
  end
end
