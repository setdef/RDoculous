# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: MIT-0
#++

module RDoculous
  module MarkdownFiles
    module Block
      class Item < Data.define(:element, :place, :kind)
        # Markdown's lists have only numbers and bullets.
        TERMS = { LALPHA: :small_letter, UALPHA: :capital, LABEL: :labels, NOTE: :labels }.freeze

        def blocks(prose) = term(prose).before(prose.blocks(element.parts))

        def small_letter(_prose) = letter("a")

        def capital(_prose) = letter("A")

        def labels(prose) = element.label ? Term.labeled(element, prose) : NoTerm.new

        private def term(prose) = TERMS[kind]&.then { public_send(it, prose) } || NoTerm.new

        private def letter(first) = Term.text((first.ord + place).chr)
      end
    end
  end
end
