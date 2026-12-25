# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later
#++

require "erb"

module RDoculous
  class FolderIndex < Data.define(:folder, :under_title)
    TEMPLATE = Template.read("theme/folder_index.html.erb")

    def initialize(folder:, under_title: "") = super

    def self.of(root) = root.folders.flat_map(&:with_folders_below).map { new(folder: it) }

    def self.path(folder) = RDoc::TopLevel.new([*folder.path, "index"].join("/")).http_url

    def path = FolderIndex.path(folder)

    def full_name = folder.path.join("/")

    alias page_name full_name

    def with_under_title(html) = with(under_title: html)

    def comment = "An index of the pages in this folder."

    def description = TEMPLATE.result_with_hash(index: self)

    def plain_title = "#{folder.name}/"

    def title = ERB::Util.h(plain_title)

    def entries = [*folder.own_pages, *folders]

    def folders = folder.folders.map { FolderIndex.new(folder: it) }

    def href(target) = RelativeUrl.between(path, target)
  end
end
