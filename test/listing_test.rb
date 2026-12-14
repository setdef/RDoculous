# frozen_string_literal: true

require_relative "test_helper"
require_relative "support/parts"

class ListingTest < Minitest::Test
  SOURCE = <<~RUBY
    # frozen_string_literal: true

    require "shop"

    # Prints the cart.
    #
    # Run it with <tt>ruby examples/cart/app.rb</tt>.
    class CartApp
      def run = puts(Shop.cart)
    end
  RUBY

  SCRIPT = <<~SH
    # Deploys the shop.
    #
    # Run it with <tt>sh demos/deploy.sh</tt>.
    rsync -a public/ shop:/var/www/
  SH

  SCRIPTS = Parts.docs(sections: RDoculous::Sections.new(all: [RDoculous::Section.new(title: nil, pattern: RDoculous::PathPattern.new(text: "demos/**"), file_types: RDoculous::FileTypes.new(extensions: %w[.sh]))]))

  def test_parses_a_ruby_file_in_examples_as_an_example = assert_instance_of RDoculous::Listing, parser

  def test_leaves_a_ruby_file_in_examples_to_rdoc_without_its_type_in_its_section = refute_instance_of RDoculous::Listing, parser(part: Parts.docs)

  def test_leaves_a_markdown_example_to_rdoc = refute_instance_of RDoculous::Listing, parser("# The cart\n", name: "examples/cart/README.md")

  def test_leaves_a_ruby_file_of_the_docs_to_rdoc = refute_instance_of RDoculous::Listing, parser(name: "lib/shop.rb", part: Parts.docs)

  def test_leaves_a_ruby_file_of_a_run_that_renders_no_examples_to_rdoc
    options = RDoc::Options.new
    top_level = RDoc::Store.new(options).add_file("/version/lib/shop.rb", relative_name: "lib/shop.rb")

    refute_instance_of RDoculous::Listing, RDoc::Parser.for(top_level, "module Shop\nend\n", options, RDoc::Stats.new(top_level.store, 1, 0))
  end

  def test_makes_a_page = assert_predicate file, :text?

  def test_adds_no_class_to_the_reference = assert_empty file.store.all_classes_and_modules

  def test_titles_the_page_with_the_file_s_name = assert_equal "<code>app.rb</code>", headings.first

  def test_shows_the_leading_comment = assert_includes html, "<p>Run it with <code>ruby examples/cart/app.rb</code>.</p>"

  def test_shows_the_source_under_its_heading = assert_equal ["<code>app.rb</code>", "Source"], headings

  def test_shows_the_whole_source_as_ruby = assert_equal [[:ruby, SOURCE]], verbatims.map { [it.format, it.text] }

  def test_shows_a_file_that_is_not_ruby_by_its_type = assert_equal [[:sh, SCRIPT]], verbatims(SCRIPT, name: "demos/deploy.sh", part: SCRIPTS).map { [it.format, it.text] }

  def test_shows_only_the_title_and_the_source_of_a_file_that_is_not_ruby = assert_equal [RDoc::Markup::Heading, RDoc::Markup::Heading, RDoc::Markup::Verbatim], document(SCRIPT, name: "demos/deploy.sh", part: SCRIPTS).parts.map(&:class)

  def test_shows_the_source_alone_without_a_leading_comment
    assert_equal ["<code>app.rb</code>", "Source"], headings("puts 1\n")
    assert_equal 1, verbatims("puts 1\n").size
  end

  def test_names_the_example_in_a_warning_about_its_comment
    warning = assert_raises(Minitest::UnexpectedWarning) { file("# The cart.\n# :call-seq:\n#   cart.total\n# Totals it.\nputs 1\n") }

    assert_equal "examples/cart/app.rb:2 Multiline directive :call-seq: should end with a blank line.\n", warning.message
  end

  private def parser(source = SOURCE, name: "examples/cart/app.rb", part: Parts.examples)
    options = RDoc::Options.new.tap { it.place(part) }
    top_level = RDoc::Store.new(options).add_file("/run/#{name}", relative_name: name)
    RDoc::Parser.for(top_level, source, options, RDoc::Stats.new(top_level.store, 1, 0))
  end

  private def file(source = SOURCE, **) = parser(source, **).scan

  private def document(source = SOURCE, **) = file(source, **).then { it.parse(it.comment) }

  private def headings(source = SOURCE, **) = document(source, **).table_of_contents.map(&:plain_html)

  private def verbatims(source = SOURCE, **) = document(source, **).parts.grep(RDoc::Markup::Verbatim)

  private def html = file.description
end
