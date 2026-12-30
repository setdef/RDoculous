# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later
#++

module RDoculous
  module MarkdownFiles
    class Delivery < Data.define(:run, :version, :look)
      def files = all.to_h { [it.path, it.text] }

      def page_files = PageFiles.new(urls: destinations.urls(run.paths))

      private def all = edition.then { [*it.sheets, VersionLlmsTxt.new(edition: it, look:)] }

      private def edition = Edition.new(run:, destinations:, standing: Standing.new(look:))

      private def destinations = Destinations.of(version, run.paths)
    end
  end
end
