# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later
#++

module RDoculous
  module MarkdownFiles
    class Edition < Data.define(:run, :destinations, :standing)
      def sheets = pages.map { Sheet.new(title:, subject: it, standing:) }

      def lists = Catalog.new(run:, destinations:).lists

      def title = run.store.options.title

      private def pages = subjects.select { destinations.pages.include?(it.path) }

      private def subjects = [*Subjects.new(run:, destinations:).all, Untold.new(title:)].uniq(&:path)
    end
  end
end
