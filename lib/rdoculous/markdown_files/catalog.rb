# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later
#++

module RDoculous
  module MarkdownFiles
    class Catalog < Data.define(:run, :destinations)
      def lists = [*folders, classes].map { PageList.new(names: it, destinations:) }

      private def folders = run.text.folders.map { FolderNames.new(folder: it) }

      private def classes = ClassNames.new(classes: run.classes)
    end
  end
end
