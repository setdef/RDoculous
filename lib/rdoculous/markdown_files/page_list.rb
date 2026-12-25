# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: MIT-0
#++

module RDoculous
  module MarkdownFiles
    class PageList < Data.define(:names, :destinations)
      def blocks = LinkList.new(title: names.title, links:).blocks

      private def links = names.to_a.to_h { |path, name| [destinations.to(path), name] }
    end
  end
end
