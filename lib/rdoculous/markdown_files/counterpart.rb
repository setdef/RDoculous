# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: MIT-0
#++

require "erb"

module RDoculous
  module MarkdownFiles
    class Counterpart < Data.define(:page, :destinations)
      def self.path(page) = page.sub(".html", ".md")

      def self.beside(page) = ERB::Util.url_encode(File.basename(path(page)))

      def sources = destinations.sources

      def of(url) = destinations.page?(Url.new(text: url, page:)) ? Counterpart.path(url) : url
    end
  end
end
