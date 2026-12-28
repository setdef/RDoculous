# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later
#++

module RDoculous
  class RunPages < Data.define(:store, :sidebar)
    def classes = store.all_classes_and_modules.reject(&:is_alias_for)

    def text = TextFiles.of(store.all_files.sort, sidebar)

    def files = text.files

    def copies = MainPageCopy.of(files)

    def indexes = FolderIndex.of(text.pages, store.index_paths)

    def added = copies + indexes

    def linked_files = store.linked_files.to_a

    def published(paths) = store.publishable.among(paths)

    def left_out = store.left_out.to_a

    def paths
      # RDoc writes index.html even without a main page.
      Set[Page::MAIN, *[*classes, *files, *added].map(&:path)]
    end
  end
end
