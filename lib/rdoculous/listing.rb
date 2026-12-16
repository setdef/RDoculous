# frozen_string_literal: true

module RDoculous
  class Listing < RDoc::Parser
    include RDoc::Parser::Text

    def initialize(top_level, content, options, stats, reference: nil)
      super(top_level, content, options, stats)
      @reference = reference
      @page = ListingPage.of(top_level, content, Inclusion.of(top_level, options, content.encoding))
    end

    def scan
      @reference&.scan
      @page.file.tap { it.comment = @page.comment }
    end
  end
end
