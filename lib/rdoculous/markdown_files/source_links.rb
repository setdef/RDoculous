# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later
#++

module RDoculous
  module MarkdownFiles
    class SourceLinks < Data.define(:hosting)
      def file(path) = line(path, hosting.file(path))

      def lines(excerpt) = line(excerpt.name, hosting.lines(excerpt))

      private def line(name, url) = [url].compact.map { Nodes.paragraph([Nodes.text("Source: "), Nodes.link(it, [Nodes.code(name)])]) }
    end
  end
end
