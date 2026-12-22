# frozen_string_literal: true

# Markup of RDoc's as the Markdown that a page's Markdown file has of it, for
# the tests of that file's parts.
module Markup
  PAGES = Set["Teapot.html", "Teapot/Cup.html", "index.html", "doc/guide_md.html"]

  RUBY = <<~RUBY
    # Heats water.
    class Teapot
      # Brews.
      def brew = 1

      # A cup.
      class Cup
      end
    end
  RUBY

  def self.store = RDoc::Store.new(RDoc::Options.new).tap do |store|
    RDoc::Parser::Ruby.new(store.add_file("lib/teapot.rb"), RUBY, store.options, RDoc::Stats.new(store, 0)).scan
    store.add_file("doc/guide.md", parser: RDoc::Parser::Simple)
    store.complete(:public)
  end

  def self.prose = RDoculous::MarkdownFiles::Prose.of("Teapot.html", store.find_class_named("Teapot"), PAGES)

  def self.written(nodes) = RDoculous::MarkdownFiles::Manuscript.new(blocks: nodes).text

  def self.markdown(text, under: 1, parser: RDoc::Markup::Parser) = written(prose.under(under, parser.parse(text)))
end
