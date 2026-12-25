# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: MIT-0
#++

module RDoculous
  module MarkdownFiles
    module Block
      class Heading < Data.define(:element)
        def nodes(prose) = [prose.heading(element.level, element.text)]
      end
    end
  end
end
