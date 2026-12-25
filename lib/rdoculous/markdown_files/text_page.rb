# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: MIT-0
#++

module RDoculous
  module MarkdownFiles
    class TextPage < Data.define(:file, :counterpart)
      def path = counterpart.page

      def blocks = [*source, *text.blocks]

      private def source = counterpart.sources.file(file.relative_name)

      private def text = FileText.of(file, counterpart)
    end
  end
end
