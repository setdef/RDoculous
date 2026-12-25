# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: MIT-0
#++

module RDoculous
  module MarkdownFiles
    class RawPiece < Data.define(:node)
      def show(html) = keep(html.read(node.literal))

      private def keep(text) = text.strip.empty? ? node.delete : node.literal = text
    end
  end
end
