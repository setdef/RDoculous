# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: MIT-0
#++

module RDoculous
  module MarkdownFiles
    class Untold < Data.define(:title)
      def path = Page::MAIN

      def blocks = [Nodes.sentence("This is the API documentation for #{title}.")]
    end
  end
end
