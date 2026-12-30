# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: MIT-0
#++

module RDoculous
  module UnnotedLookalikes
    # An address without a scheme. RDoc links it as a path from the page.
    BARE = /\Awww\./

    # RDoc writes each node of a line in here, and a link's text in here again.
    def traverse_inline_nodes(nodes) = nodes.each { |node| as(BracketedWords.lookalike?(node)) { super([node]) } }

    # RDoc gives an address in the text as the link's text too, and gives the
    # text of any other link apart.
    def gen_url(url, text) = BARE.match?(text) ? as(true) { super } : super

    private def as(lookalike)
      outer = @lookalike
      @lookalike = lookalike
      yield
    ensure
      @lookalike = outer
    end

    private def note_links(html) = (super unless @lookalike)
  end
end
