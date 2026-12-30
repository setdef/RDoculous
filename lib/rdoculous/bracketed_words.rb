# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: MIT-0
#++

module RDoculous
  module BracketedWords
    def self.lookalike?(node) = (node[:lookalike] if node.is_a?(Hash))

    def self.mark(node) = (node[:lookalike] = BracketedWord.new(target: node[:url]).lookalike? if node[:type] == :TIDYLINK)

    # RDoc's nodes of word[target] and {word}[target] are the same, but it reads
    # the first as one token.
    private def scan_token = super.tap { |type, _, node| BracketedWords.mark(node) if type == :node }
  end
end
