# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: MIT-0
#++

module RDoculous
  module MarkdownFiles
    class Manuscript < Data.define(:blocks)
      def text = Draft.of(Nodes.holding(:document, blocks)).final
    end
  end
end
