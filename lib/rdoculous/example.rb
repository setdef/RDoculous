# frozen_string_literal: true

module RDoculous
  class Example < RDoc::Parser
    include RDoc::Parser::Text

    def initialize(top_level, content, options, stats)
      super
      @page = ExamplePage.new(file: top_level, source: content)
    end

    def scan = @page.file.tap { it.comment = @page.comment }
  end
end
