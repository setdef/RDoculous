# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

# A project that uses what RDoc offers: its markups, its directives, the kinds of
# code that it documents, and signatures. Some of its files are RDoc's own: the
# references for its two markups, so that a release of RDoc brings what it adds
# to them, and code that hides some of itself from the docs.
module RDocShowcase
  def self.of_rdoc_s(path) = File.read(File.join(Gem.loaded_specs.fetch("rdoc").full_gem_path, path))

  README = <<~RDOC
    = Shop

    Sells tea. See Shop::Cart, Shop::Cart#add, and {how to use it}[rdoc-ref:docs/usage.rdoc].

    == Install

      gem install shop
  RDOC

  USAGE = <<~RDOC
    = Using the shop

    {The cart}[rdoc-ref:Shop::Cart], {its prices}[rdoc-ref:Shop::Cart@Prices],
    {the website}[https://example.com/], {about us}[/about.html],
    docs/guide.md@Set+up, {setting up}[guide.md#set-up], and
    {the extension}[c%23.rdoc].
  RDOC

  RUBY = <<~RUBY
    # The shop. Sells tea.
    #
    # :include: ../docs/.notice.txt
    module Shop
      # How many.
      LIMIT = 2

      UNDOCUMENTED = 1

      # What a cart shares.
      module Countable
        # Counts.
        def count = 0
      end

      # A cart.
      #
      # == Prices
      #
      # In cents.
      class Cart
        include Countable
        extend Comparable

        # The items.
        attr_reader :items

        attr_accessor :note

        # :call-seq:
        #   add(item) -> cart
        #   add { |cart| ... } -> cart
        #
        # Adds +item+. See #remove and Shop::LIMIT. To keep the cart, call `save`.
        #
        # == Example
        #
        #   cart.add(:tea) # => cart
        def add(item)
          super
        end

        # Removes.
        def remove(*items, all: false, **options) # :yields: item
          yield items
        end
        alias delete remove

        # Makes an empty one.
        def self.empty = new

        # Compares.
        def <=>(other) = 0

        # :section: Storage
        # Where a cart goes.

        # Saves.
        def save = true

        # :section:

        ##
        # :method: ghost
        # A method that no code defines.

        protected

        # Protected.
        def secret = 1

        private

        # Private.
        def whisper = 1
      end

      # Another.
      class Shelf < Cart
        # Overrides.
        def save = super
      end

      # Another name.
      Basket = Cart

      # :markup: tomdoc
      #
      # Public: Pours tea.
      #
      # cups - The Integer number of cups.
      #
      # Returns nothing.
      def self.pour(cups) = nil
    end
  RUBY

  SIGNATURES = <<~RBS
    module Shop
      class Cart
        attr_reader items: Array[Symbol]

        def add: (Symbol item) -> Cart
               | () { (Cart) -> void } -> Cart

        # From the signature, with *emphasis*.
        def save: () -> bool

        def self.empty: () -> Cart
      end

      # Only in a signature.
      class Receipt
        # Prints.
        def print: () -> void
      end
    end
  RBS

  # A page at Docs/Index.html, beside those of docs/.
  INDEX = <<~RUBY
    # The docs.
    module Docs
      # Finds a page.
      class Index
      end
    end
  RUBY

  C = <<~C
    /* Brews. */
    void Init_kettle(void) {
      VALUE cKettle = rb_define_class("Kettle", rb_cObject);
      rb_define_method(cKettle, "boil", boil, 0);
    }
  C

  # Files outside lib/ and docs/. RDoc finds the hidden one only because the
  # .document beside it lists it.
  ELSEWHERE = {
    "LICENSE" => "Copy the shop.\n",
    "Rakefile" => "task(:test) { ENV['CI'] }\n",
    "app/till.rb" => "# Counts.\nclass Till\nend\n",
    "examples/order/README.md" => "# Order\n",
    "ext/kettle.c" => C,
    "tools/.document" => "press.rb .notes.rdoc\n",
    "tools/.notes.rdoc" => "= Notes\n",
    "tools/press.rb" => "# Presses.\nclass Press\nend\n",
  }.freeze

  # HTML that a browser could read in more than one way.
  FRAMES = "<div>\n<frameset><script>1</script>\n</div>\n"

  # The class +name+ with the comment +text+, in Markdown.
  def self.commented(name, text) = "# :markup: markdown\n#\n#{text.gsub(/^/, '# ').gsub(/ +$/, '')}class #{name}\nend\n"

  # RDoc's references link to each other from one folder.
  FILES = {
    "README.rdoc" => README,
    "rdoc.rdoc" => of_rdoc_s("doc/markup_reference/rdoc.rdoc"),
    "docs/usage.rdoc" => USAGE,
    "docs/guide.md" => "# Guide\n\n## Set up\n",
    "docs/c#.rdoc" => "= The extension\n",
    "docs/.notice.txt" => "Included text.\n",
    "lib/shop.rb" => RUBY,
    "lib/markdown.rb" => commented("Markdown", of_rdoc_s("doc/markup_reference/markdown.md")),
    "lib/frames.rb" => commented("Frames", FRAMES),
    "lib/docs.rb" => INDEX,
    "lib/class_module.rb" => of_rdoc_s("lib/rdoc/code_object/class_module.rb"),
    "lib/to_test.rb" => of_rdoc_s("lib/rdoc/markup/to_test.rb"),
    "sig/shop.rbs" => SIGNATURES,
    **ELSEWHERE,
  }.freeze

  WITHOUT_CODE = FILES.slice("README.rdoc", "rdoc.rdoc").freeze

  # Each option changes at least one page of the project. In RDoc 8.1.0,
  # hyperlink_all links only a method's name in code.
  OPTIONS = <<~YAML
    markup: markdown
    visibility: :private
    hyperlink_all: true
    show_hash: true
    line_numbers: true
    embed_mixins: true
    autolink_excluded_words:
    - Shop
    footer_content:
      Shop:
        Website: https://example.com/
  YAML
end
