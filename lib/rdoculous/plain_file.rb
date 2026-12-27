# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: MIT-0
#++

module RDoculous
  module PlainFile
    MARKUP = %r{(?:\.(?:rdoc|txt)|(?:\A|/)README)\z}i

    def self.text_of?(object) = object.is_a?(RDoc::TopLevel) && object.plain?

    # RDoc gives its parser of plain text each file that no other parser takes.
    def plain? = parser == RDoc::Parser::Simple && !MARKUP.match?(relative_name)
  end
end
