# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: MIT-0
#++

module RDoculous
  class BracketedWord < Data.define(:word, :target)
    # In code, a dot can come before a method's name, as in row[user.id], and two
    # colons are in the name of a class. So a file's name counts only with an
    # extension that files have, and a scheme only with one colon.
    ADDRESS = %r{
      (?<name>[[:word:].~%+@-]){0}
      (?<rest>(?:[?\#][[:word:].~%+@:=&-]*)*){0}
      \A(?:
        (?:[a-z][a-z\d+.-]+:(?!:)|www\.).*
        |\#[[:word:].~%+@:-]+
        |\g<name>*/(?:\g<name>|/)*\g<rest>
        |\g<name>+\.(?:html?|md|markdown|rdoc|txt|pdf|rbs?|erb|gemspec|css|js|json|ya?ml|toml|xml|csv|png|jpe?g|gif|svg|webp)\g<rest>
      )\z
    }xi

    def self.of(node) = new(word: node[:children].join, target: node[:url])

    def lookalike = (to_s unless ADDRESS.match?(target))

    private def to_s = "#{word}[#{target}]"
  end
end
