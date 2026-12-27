# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: MIT-0

require_relative "test_helper"
require_relative "support/destinations"

class MarkdownClassTest < Minitest::Test
  RUBY = <<~RUBY
    # Tea.
    module Teapot
      # What has a size.
      module Sized
        # The size of a cup.
        CUP = 250

        # Its size.
        attr_reader :size

        # Whether it's big.
        def big? = true
      end

      # Holds water.
      class Vessel
        # Makes a vessel.
        def initialize(size) = @size = size
      end

      # = Teapot::Kettle
      #
      # Boils water for a Teapot::Vessel.
      #
      # == Limits
      #
      # At most MAX.
      class Kettle < Vessel
        include Comparable
        include Sized
        extend Enumerable
        extend Sized

        # The most it holds.
        MAX = 2

        SPOUTS = 1

        # The lid.
        attr_accessor :lid

        # Makes a kettle.
        def initialize(size, lid: nil)
          super(size)
        end

        # :call-seq:
        #   kettle.brew(minutes: 3) -> cup
        #   kettle.brew { |progress| ... } -> cup
        #
        # Brews.
        #
        # = Errors
        #
        # None. See #lid.
        def brew(minutes: 3) = 1

        alias steep brew

        # Its heat.
        protected def heat(*args) = 1

        # :section: Care
        #
        # How to clean it.

        def rinse = 1
      end

      # Nothing.
      class Cup
      end
    end
  RUBY

  PAGES = Set["Teapot.html", "Teapot/Kettle.html", "Teapot/Vessel.html", "Teapot/Sized.html", "Teapot/Cup.html"].freeze

  KETTLE = <<~MARKDOWN
    # class Teapot::Kettle

    ## Signatures

    - `#lid` (`attr_accessor`): `String?`
    - `::new(size, lid: nil)`: `(Integer size, ?lid: String?) -> void`
    - `#brew(minutes: 3) -> cup`, `#brew { |progress| ... } -> cup`: `(minutes: Integer) -> Cup | () { (Float) -> void } -> Cup`
    - `#steep`
    - `#heat(*args)` (`protected`)
    - `#rinse()`

    ## Description

    Boils water for a [`Teapot::Vessel`](Vessel.md).

    ### Limits

    At most [`MAX`](Kettle.md#MAX).

    ## Definition

    Ancestors: [`Teapot::Sized`](Sized.md) (included), `Comparable` (included), [`Teapot::Vessel`](Vessel.md) (superclass), `Object` (superclass)

    Extended by: `Enumerable`, [`Teapot::Sized`](Sized.md)

    Defined in: `lib/teapot.rb`

    ## Constants

    ### `::MAX`

    The most it holds.

    ### `::SPOUTS`

    ## Attributes

    ### `#lid` (`attr_accessor`)

    ```rbs
    String?
    ```

    The lid.

    ## Class methods

    ### `::new`

    ```ruby
    new(size, lid: nil)
    ```

    ```rbs
    (Integer size, ?lid: String?) -> void
    ```

    Makes a kettle.

    Calls the superclass's method: [`Teapot::Vessel::new`](Vessel.md#method-c-new)

    ## Instance methods

    ### `#brew`

    ```ruby
    brew(minutes: 3) -> cup
    brew { |progress| ... } -> cup
    ```

    ```rbs
    (minutes: Integer) -> Cup
    () { (Float) -> void } -> Cup
    ```

    Brews.

    #### Errors

    None. See [`lid`](Kettle.md#attribute-i-lid).

    Also aliased as: [`steep`](Kettle.md#method-i-steep)

    ### `#steep`

    ```ruby
    steep
    ```

    Alias for: [`brew`](Kettle.md#method-i-brew)

    ## Protected instance methods

    ### `#heat` (`protected`)

    ```ruby
    heat(*args)
    ```

    Its heat.

    ## Care

    How to clean it.

    ### Instance methods

    #### `#rinse`

    ```ruby
    rinse()
    ```
  MARKDOWN

  TYPES = {
    "lid" => ["String?"],
    "new" => ["(Integer size, ?lid: String?) -> void"],
    "brew" => ["(minutes: Integer) -> Cup", "() { (Float) -> void } -> Cup"],
  }.freeze

  def test_has_what_the_page_has_with_the_signatures_first = assert_equal KETTLE, markdown("Teapot::Kettle")

  def test_leaves_out_a_list_of_signatures_without_a_member_that_has_one = assert_equal "# class Teapot::Cup\n\n## Description\n\nNothing.\n\n## Definition\n\nAncestors: `Object` (superclass)\n\nDefined in: `lib/teapot.rb`\n", markdown("Teapot::Cup")

  HOSTING = RDoculous::Hosting.new(root: "https://github.com/tea/pot/blob", ref: "v1.0", prefix: "")

  def test_leads_each_method_to_the_lines_that_define_it = assert_equal(
    { "::new" => "43-45", "#brew" => "56", "#steep" => "56", "#heat" => "61", "#rinse" => "67" }.to_h { |method, lines| [method, "[`lib/teapot.rb:#{lines}`](https://github.com/tea/pot/blob/v1.0/lib/teapot.rb##{lines.split('-').map { "L#{it}" }.join('-')})"] },
    markdown("Teapot::Kettle", hosting: HOSTING).split(/^#+ (?=`)/).drop(1).to_h { [it[/`(.*?)`/, 1], it[/^Source: (.*)$/, 1]] }.compact
  )

  def test_leads_a_method_to_its_lines_last = assert_includes markdown("Teapot::Kettle", hosting: HOSTING), "Also aliased as: [`steep`](Kettle.md#method-i-steep)\n\nSource: [`lib/teapot.rb:56`]"

  def test_is_at_the_path_of_the_page = assert_equal "Teapot/Cup.html", page("Teapot::Cup").path

  def test_leads_to_a_page_without_a_markdown_file_as_the_page_does = assert_includes markdown("Teapot::Kettle", without: "Teapot/Vessel.html"), "(Vessel.html#method-c-new)"

  def test_says_when_a_member_has_no_comment = assert_includes entry(RDoculous::ClassPage::Routine.new(store.find_class_named("Teapot::Vessel").method_list.first.tap { |method| method.define_singleton_method(:comment) { nil } })), "Not documented.\n"

  def test_leaves_out_the_text_that_the_page_leaves_out = refute_includes entry(RDoculous::ClassPage::Routine.new(store.find_class_named("Teapot::Vessel").method_list.first.tap { |method| method.define_singleton_method(:skip_description?) { true } })), "Makes a vessel."

  def test_names_an_alias_that_has_no_entry = assert_includes entry(RDoculous::ClassPage::Routine.new(store.find_class_named("Teapot::Vessel").method_list.first.tap { |method| method.define_singleton_method(:aliases) { [RDoc::AnyMethod.new("old")] } })), "Also aliased as: `old`\n"

  private def markdown(name, **) = RDoculous::MarkdownFiles::Manuscript.new(blocks: page(name, **).blocks).text

  private def entry(member) = RDoculous::MarkdownFiles::Manuscript.new(blocks: RDoculous::MarkdownFiles::Entry.new(member:, links: RDoculous::MarkdownFiles::Links.new(klass: store.find_class_named("Teapot::Kettle"), counterpart: counterpart("Teapot/Kettle.html"))).blocks).text

  private def page(name, without: nil, hosting: RDoculous::NoHosting::NONE) = RDoculous::MarkdownFiles::NamespacePage.new(klass: store.find_class_named(name), counterpart: counterpart("#{name.gsub('::', '/')}.html", without:, hosting:))

  private def counterpart(page, without: nil, hosting: RDoculous::NoHosting::NONE) = Destinations.to(PAGES - [without], hosting:).from(page)

  private def store = @store ||= RDoc::Store.new(RDoc::Options.new).tap do |store|
    RDoc::Parser::Ruby.new(store.add_file("lib/teapot.rb"), RUBY, store.options, RDoc::Stats.new(store, 0)).scan
    store.complete(:protected)
    kettle = store.find_class_named("Teapot::Kettle")
    [*kettle.method_list, *kettle.attributes].each { it.type_signature_lines = TYPES[it.name] }
  end
end
