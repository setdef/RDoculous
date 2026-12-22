# frozen_string_literal: true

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
