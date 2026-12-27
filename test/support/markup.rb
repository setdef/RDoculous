# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

require_relative "destinations"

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

  def self.store(options = {}) = RDoc::Store.new(RDoc::Options.new(options)).tap do |store|
    RDoc::Parser::Ruby.new(store.add_file("lib/teapot.rb"), RUBY, store.options, RDoc::Stats.new(store, 0)).scan
    store.add_file("doc/guide.md", parser: RDoc::Parser::Simple)
    store.complete(:public)
  end

  def self.prose(options = {}) = RDoculous::MarkdownFiles::Prose.of(store(options).find_class_named("Teapot"), Destinations.to(PAGES).from("Teapot.html"))

  def self.written(nodes) = RDoculous::MarkdownFiles::Manuscript.new(blocks: nodes).text

  def self.markdown(text, parser: RDoc::Markup::Parser, options: {}) = written(prose(options).blocks([parser.parse(text)]))
end
