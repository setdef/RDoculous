# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: MIT-0
#++

module RDoculous
  class BracketedWord < Data.define(:word, :target)
    # Code has slashes and # too, as in heap[i/2] and param[#write], and a dot can
    # come before a method's name, as in row[user.id]. So a path counts only with
    # an extension that files have. Two colons are in the name of a class.
    ADDRESS = %r{
      \A(?:
        (?:[a-z][a-z\d+.-]+:(?!:)|//|www\.).*
        |[[:word:]./~%+@-]+\.(?:html?|md|markdown|rdoc|txt|pdf|rbs?|erb|gemspec|css|js|json|ya?ml|toml|xml|csv|png|jpe?g|gif|svg|webp)(?:[?\#@][[:word:].~%+@:=&-]*)*
      )\z
    }xi

    def self.of(node) = new(word: node[:children].join, target: node[:url])

    def lookalike = (to_s unless ADDRESS.match?(target))

    private def to_s = "#{word}[#{target}]"
  end
end
