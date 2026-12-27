# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later
#++

require "erb"

module RDoculous
  class FolderIndex < Data.define(:folder, :paths, :under_title)
    TEMPLATE = Template.read("theme/folder_index.html.erb")

    def initialize(folder:, paths:, under_title: "") = super

    def self.of(root, paths) = root.folders.flat_map(&:with_folders_below).map { new(folder: it, paths:) }

    def path = paths.of(full_name)

    def full_name = folder.path.join("/")

    alias page_name full_name

    def with_under_title(html) = with(under_title: html)

    def comment = "An index of the pages in this folder."

    def description = TEMPLATE.result_with_hash(index: self)

    def plain_title = "#{folder.name}/"

    def title = ERB::Util.h(plain_title)

    def entries = [*folder.own_pages, *folders]

    def folders = folder.folders.map { FolderIndex.new(folder: it, paths:) }

    def href(entry) = RelativeUrl.to_file(path, entry.path)
  end
end
