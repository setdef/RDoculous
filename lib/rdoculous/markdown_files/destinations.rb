# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later
#++

module RDoculous
  module MarkdownFiles
    class Destinations < Data.define(:pages, :sources)
      def self.of(version, pages) = new(pages:, sources: SourceLinks.new(hosting: version.hosting))

      def to(page) = from(LlmsTxt::PATH).of(RelativeUrl.to_file(LlmsTxt::PATH, page))

      def urls(paths) = paths.to_h { [it, to(it)] }

      def from(page) = Counterpart.new(page:, destinations: self)

      def page?(url) = url.leads_to?(pages)
    end
  end
end
