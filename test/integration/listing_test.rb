# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: MIT-0

require_relative "../test_helper"
require_relative "../support/parts"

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

  SCRIPTS = Parts.docs(sections: RDoculous::Sections.new(all: [RDoculous::Section.new(title: nil, pattern: RDoculous::PathPattern.new(text: "demos/**"), file_rules: RDoculous::FileRules.new(listed: RDoculous::FileTypes.new(extensions: %w[.sh])))]))

  CART = "module Shop\n  # A cart.\n  class Cart\n  end\nend\n"

  CART_TYPES = "module Shop\n  class Cart\n  end\nend\n"

  CODE = Parts.docs(sections: RDoculous::Sections.new(all: [RDoculous::CatchAllSection.new(title: "Code", file_rules: RDoculous::FileRules.new(listed: RDoculous::FileTypes.new(extensions: %w[.rb .rbs])))]))

  def test_parses_a_ruby_file_in_examples_as_an_example = assert_instance_of RDoculous::Listing, parser

  def test_leaves_a_ruby_file_in_examples_to_rdoc_without_its_type_in_its_section = refute_instance_of RDoculous::Listing, parser(part: Parts.docs)

  def test_leaves_a_markdown_example_to_rdoc = refute_instance_of RDoculous::Listing, parser("# The cart\n", name: "examples/cart/README.md")

  def test_leaves_a_ruby_file_of_the_docs_to_rdoc = refute_instance_of RDoculous::Listing, parser(name: "lib/shop.rb", part: Parts.docs)

  def test_leaves_a_ruby_file_of_a_run_that_renders_no_examples_to_rdoc
    options = RDoc::Options.new
    top_level = RDoc::Store.new(options).add_file("/version/lib/shop.rb", relative_name: "lib/shop.rb")

    refute_instance_of RDoculous::Listing, RDoc::Parser.for(top_level, "module Shop\nend\n", options, RDoc::Stats.new(top_level.store, 1, 0))
  end

  def test_makes_a_page_of_a_ruby_file_of_the_reference_with_a_listing_and_adds_its_classes = assert_equal [true, %w[Shop Shop::Cart]], page_and_classes(CART, "lib/shop/cart.rb")

  def test_makes_a_page_of_a_signature_of_the_reference_with_a_listing_and_adds_its_classes = assert_equal [true, %w[Shop Shop::Cart]], page_and_classes(CART_TYPES, "sig/shop/cart.rbs")

  def test_makes_a_page_of_a_signature_in_sig_examples_with_a_listing_and_adds_its_classes = assert_equal [true, %w[Shop Shop::Cart]], page_and_classes(CART_TYPES, "sig/examples/cart.rbs")

  def test_makes_a_page_of_a_ruby_file_with_a_listing_that_its_section_keeps_out_of_the_reference_and_adds_no_class = assert_equal [true, []], page_and_classes(CART, "lib/shop/cart.rb", part: quiet(RDoculous::FileTypes::RUBY))

  def test_leaves_a_ruby_file_anywhere_without_a_listing_to_rdoc = assert_instance_of RDoc::Parser::Ruby, parser(name: "app/shop.rb", part: Parts.docs)

  def test_reads_no_code_that_its_section_keeps_out_of_the_reference = assert_equal([nil, nil], { "lib/shop/cart.rb" => CART, "sig/shop/cart.rbs" => CART_TYPES }.map { |name, source| parser(source, name:, part: quiet) })

  def test_leaves_each_page_of_a_section_that_keeps_its_code_out_of_the_reference_to_rdoc = assert_equal [RDoc::Parser::Simple, RDoculous::GitHubMarkdown::Parser], %w[lib/shop/NOTES lib/shop/notes.md].map { parser("Notes\n", name: it, part: quiet).class }

  def test_shows_the_source_of_a_ruby_file_of_the_reference_with_a_listing = assert_equal [[:ruby, CART]], verbatims(CART, name: "lib/shop/cart.rb", part: CODE).map { [it.format, it.text] }

  def test_makes_a_page = assert_predicate file, :text?

  def test_adds_no_class_to_the_reference = assert_empty file.store.all_classes_and_modules

  def test_titles_the_page_with_the_file_s_name = assert_equal "<code>app.rb</code>", headings.first

  def test_shows_the_leading_comment = assert_includes html, "<p>Run it with <code>ruby examples/cart/app.rb</code>.</p>"

  def test_shows_the_source_under_its_heading = assert_equal [[1, "<code>app.rb</code>"], [2, "Source"]], document.table_of_contents.map { [it.level, it.plain_html] }

  def test_shows_the_whole_source_as_ruby = assert_equal [[:ruby, SOURCE]], verbatims.map { [it.format, it.text] }

  def test_shows_a_file_that_is_not_ruby_by_its_type = assert_equal [[:sh, SCRIPT]], verbatims(SCRIPT, name: "demos/deploy.sh", part: SCRIPTS).map { [it.format, it.text] }

  def test_shows_only_the_title_and_the_source_of_a_file_that_is_not_ruby = assert_equal [RDoc::Markup::Heading, RDoc::Markup::Heading, RDoc::Markup::Verbatim], document(SCRIPT, name: "demos/deploy.sh", part: SCRIPTS).parts.map(&:class)

  def test_shows_the_source_alone_without_a_leading_comment
    assert_equal ["<code>app.rb</code>", "Source"], headings("puts 1\n")
    assert_equal 1, verbatims("puts 1\n").size
  end

  def test_shows_the_leading_comment_in_the_markup_its_directive_gives = assert_includes html_of("# :markup: markdown\n#\n# Run [it](https://example.com/run).\nputs 1\n"), "<p>Run <a href=\"https://example.com/run\">it</a>.</p>"

  def test_shows_the_leading_comment_in_the_markup_the_first_comment_of_the_file_gives = assert_includes html_of("# :markup: markdown\n\nrequire \"shop\"\n\n# Run [it](https://example.com/run).\n\nputs 1\n"), "<p>Run <a href=\"https://example.com/run\">it</a>.</p>"

  def test_names_the_example_in_a_warning_about_its_comment
    warning = assert_raises(Minitest::UnexpectedWarning) { file("# The cart.\n# :call-seq:\n#   cart.total\n# Totals it.\nputs 1\n") }

    assert_equal "examples/cart/app.rb:2 Multiline directive :call-seq: should end with a blank line.\n", warning.message
  end

  def test_reads_the_leading_comment_in_the_markup_that_the_options_give = assert_includes html_of("# Prints **the cart**.\nputs 1\n", options: { "markup" => "markdown" }), "<p>Prints <strong>the cart</strong>.</p>"

  def test_reads_the_leading_comment_in_the_markup_of_its_directive_whatever_the_options_give = assert_includes html_of("# :markup: rdoc\n# Prints **the cart**.\nputs 1\n", options: { "markup" => "markdown" }), "<p>Prints **the cart**.</p>"

  def test_includes_a_file_of_the_version_in_the_leading_comment = assert_includes html_of("# Prints the cart.\n#\n# :include: notes.txt\nputs 1\n", files: { "examples/cart/notes.txt" => "Run it with <tt>ruby</tt>.\n" }), "<p>Run it with <code>ruby</code>.</p>"

  def test_includes_a_file_from_the_root_of_the_version_in_the_leading_comment = assert_includes html_of("# Prints the cart.\n#\n# :include: NOTES.txt\nputs 1\n", files: { "NOTES.txt" => "From the root.\n" }), "<p>From the root.</p>"

  def test_includes_a_file_without_a_page_in_the_leading_comment = assert_includes html_of("# Prints the cart.\n#\n# :include: notes.txt\nputs 1\n", part: Parts.examples(all: { "examples/cart/notes.txt" => "Run it with <tt>ruby</tt>.\n" })), "<p>Run it with <code>ruby</code>.</p>"

  def test_stops_at_a_file_the_leading_comment_includes_from_outside_the_version
    error = assert_raises(RDoculous::Error) { html_of("# Prints the cart.\n#\n# :include: ../../../secret.txt\nputs 1\n", files: { "../secret.txt" => "A secret.\n" }) }

    assert_equal "examples/cart/app.rb includes ../../../secret.txt, which is outside the version's files", error.message
  end

  # RDoc drops files of these types before it reads them.
  DROPPED = %w[a.class a.eps a.erb a.scpt.txt a.svg a.ttf a.yml a.tags].map { "examples/#{it}" }

  def test_makes_a_page_of_each_file_that_rdoc_drops_by_its_type_when_with_files_lists_the_type = assert_equal DROPPED.sort, parsed(DROPPED.to_h { [it, "!_TAG_ a: 1\n"] }, listed: %w[.class .eps .erb .txt .svg .ttf .yml .tags]).first

  def test_drops_a_file_as_rdoc_does_without_its_type_in_with_files = assert_equal ["examples/a.rb"], parsed({ "examples/a.rb" => "puts 1\n", "examples/a.yml" => "a: 1\n" }, listed: %w[.rb]).first

  def test_leaves_out_the_page_of_a_binary_file_and_says_why
    pages, store = parsed({ "examples/logo.png" => "\x89PNG\x00".b }, listed: %w[.png])

    assert_equal [[], Set["leaving out the page of examples/logo.png, whose bytes aren't text"]], [pages, store.left_out]
  end

  # RDoc looks at the first 1024 bytes alone to tell whether a file is binary.
  # RDoc looks at the first 1024 bytes alone to tell whether a file is binary,
  # and warns of the rest.
  def test_leaves_out_the_page_of_a_file_whose_later_bytes_aren_t_text
    verbose = $VERBOSE
    $VERBOSE = nil
    pages, store = parsed({ "examples/late.txt" => "#{'a' * 2000}\n\xff\n".b }, listed: %w[.txt])

    assert_equal [[], Set["leaving out the page of examples/late.txt, whose bytes aren't text"]], [pages, store.left_out]
  ensure
    $VERBOSE = verbose
  end

  def test_says_nothing_of_a_binary_file_without_its_type_in_with_files = assert_empty parsed({ "examples/logo.png" => "\x89PNG\x00".b }, listed: %w[.rb]).last.left_out

  # The pages that a run of +files+ writes, and its store.
  private def parsed(files, listed:) = Dir.mktmpdir do |parent|
    root = File.realpath(parent)
    paths = files.map do |file, bytes|
      File.join(root, file).tap do
        FileUtils.mkdir_p(File.dirname(it))
        File.binwrite(it, bytes)
      end
    end
    section = RDoculous::Section.new(title: nil, pattern: RDoculous::PathPattern.new(text: "examples/**"), file_rules: RDoculous::FileRules.new(listed: RDoculous::FileTypes.new(extensions: listed)))
    rdoc = RDoc::RDoc.new
    rdoc.options = RDoc::Options.new.tap { it.place(Parts.docs(documented: Set[], sections: RDoculous::Sections.new(all: [section]))) }
    rdoc.options.root = Pathname(root)
    rdoc.options.verbosity = 0
    rdoc.store = RDoc::Store.new(rdoc.options)
    [rdoc.parse_files(paths).map(&:relative_name).sort, rdoc.store]
  end

  # RDoc::Parser.for reads the file on disk, to tell whether it is binary.
  private def parser(source = SOURCE, name: "examples/cart/app.rb", part: Parts.examples, files: {}, options: {}) = Dir.mktmpdir do |parent|
    run = File.join(parent, "version")
    files.merge(name => source).each do |file, text|
      FileUtils.mkdir_p(File.dirname(File.join(run, file)))
      File.write(File.join(run, file), text)
    end
    path = File.join(run, name)
    options = RDoc::Options.new(options).tap { it.place(part) }
    options.root = Pathname(run)
    options.rdoc_include = [run]
    top_level = RDoc::Store.new(options).add_file(path, relative_name: name)
    made = RDoc::Parser.for(top_level, source, options, RDoc::Stats.new(top_level.store, 1, 0))
    block_given? ? yield(made) : made
  end

  # The scan reads included files, so it comes before the folder is deleted.
  private def file(source = SOURCE, **) = parser(source, **, &:scan)

  private def document(source = SOURCE, **) = file(source, **).then { it.parse(it.comment) }

  private def headings(source = SOURCE, **) = document(source, **).table_of_contents.map(&:plain_html)

  private def verbatims(source = SOURCE, **) = document(source, **).parts.grep(RDoc::Markup::Verbatim)

  private def html = file.description

  private def html_of(source, **) = file(source, **).description

  private def quiet(listed = RDoculous::FileTypes::NONE) = Parts.docs(sections: RDoculous::Sections.new(all: [RDoculous::CatchAllSection.new(title: "Code", file_rules: RDoculous::FileRules.new(listed:, referenced: RDoculous::FileTypes::NONE))]))

  private def page_and_classes(source, name, part: CODE) = file(source, name:, part:).then { [it.text?, it.store.all_classes_and_modules.map(&:full_name).sort] }
end
