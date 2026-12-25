# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later
#++

module RDoculous
  module MarkdownFiles
    class Subjects < Data.define(:run, :destinations)
      def all = [*classes, *texts, *copies, *indexes]

      private def classes = run.classes.map { NamespacePage.new(klass: it, counterpart: of(it)) }

      private def texts = run.files.map { TextPage.new(file: it, counterpart: of(it)) }

      private def copies = run.copies.map { TextPage.new(file: it.file, counterpart: of(it)) }

      private def indexes = run.indexes.map { IndexPage.new(index: it, counterpart: of(it)) }

      private def of(page) = destinations.from(page.path)
    end
  end
end
