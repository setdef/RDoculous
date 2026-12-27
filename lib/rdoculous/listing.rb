# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: MIT-0
#++

module RDoculous
  class Listing < RDoc::Parser
    include RDoc::Parser::Text

    def initialize(top_level, content, options, stats, reference:)
      super(top_level, content, options, stats)
      @reference = reference
      @page = ListingPage.new(file: top_level, source: ListedSource.of(content, top_level.relative_name, Inclusion.of(top_level, options, content.encoding)))
    end

    def scan
      @reference&.scan
      @page.file.tap { it.comment = @page.comment }
    end
  end
end
