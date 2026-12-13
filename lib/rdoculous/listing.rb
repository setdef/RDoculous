# frozen_string_literal: true

module RDoculous
  class Listing < RDoc::Parser
    include RDoc::Parser::Text

    RUBY = /\.rb\z/

    def self.ruby?(path) = RUBY.match?(path)

    def self.example?(path, options) = ruby?(path) && Examples.include?(options.in_version(path))

    def initialize(top_level, content, options, stats)
      super
      @page = ListingPage.new(file: top_level, source: content, path: options.in_version(top_level.relative_name))
    end

    def scan = @page.file.tap { it.comment = @page.comment }
  end
end
