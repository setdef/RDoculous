# frozen_string_literal: true

module RDoculous
  module MarkdownFiles
    module Block
      class Item < Data.define(:element, :place, :kind)
        # Markdown has numbered lists, and neither letters nor terms, so an
        # item of a list with either starts with its own.
        TERMS = { LALPHA: :small_letter, UALPHA: :capital, LABEL: :labels, NOTE: :labels }.freeze

        def blocks(prose) = term(prose).before(prose.blocks(element.parts))

        def small_letter(_prose) = letter("a")

        def capital(_prose) = letter("A")

        def labels(prose) = Term.labeled(element, prose)

        private def term(prose) = TERMS[kind]&.then { public_send(it, prose) } || NoTerm.new

        private def letter(first) = Term.text((first.ord + place).chr)
      end
    end
  end
end
