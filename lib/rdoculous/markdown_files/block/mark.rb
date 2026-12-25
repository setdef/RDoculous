# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: MIT-0
#++

module RDoculous
  module MarkdownFiles
    module Block
      class Mark < Data.define(:element)
        # commonmarker writes a blank line wherever Markdown needs one.
        TYPES = { RDoc::Markup::BlankLine => Array.new, RDoc::Markup::Rule => [:thematic_break] }.freeze

        def nodes(_prose) = TYPES.fetch(element.class).map { Commonmarker::Node.new(it) }
      end
    end
  end
end
