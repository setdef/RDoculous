# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: MIT-0
#++

module RDoculous
  module MarkdownFiles
    module Block
      class Verbatim < Data.define(:element)
        def nodes(prose) = [Nodes.fence(language(prose).to_s, code)]

        private def language(prose) = element.format || prose.language(code)

        private def code = element.text.rstrip
      end
    end
  end
end
