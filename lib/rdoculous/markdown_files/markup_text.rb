# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: MIT-0
#++

module RDoculous
  module MarkdownFiles
    class MarkupText < Data.define(:document, :prose)
      def blocks = prose.blocks([document])
    end
  end
end
