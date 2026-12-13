# frozen_string_literal: true

module RDoculous
  class Listing < RDoc::Parser
    include RDoc::Parser::Text

    def initialize(top_level, content, options, stats)
      super
      @page = ListingPage.of(top_level, content, options.in_version(top_level.relative_name))
    end

    def scan = @page.file.tap { it.comment = @page.comment }
  end
end
