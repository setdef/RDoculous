# frozen_string_literal: true

module RDoculous
  module MarkdownFiles
    module Block
      class NoTerm < Data.define
        def before(blocks) = blocks
      end
    end
  end
end
