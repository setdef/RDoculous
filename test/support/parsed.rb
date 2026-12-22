# frozen_string_literal: true

# The classes and methods of a parsed file, for the tests of what a class's
# page holds of them.
module Parsed
  RUBY = <<~RUBY
    module Teapot
      # = Teapot::Kettle
      #
      # Heats water.
      class Kettle
        # The largest capacity.
        MAX = 2

        # The capacity.
        attr_reader :capacity

        attr_writer :leaf

        attr_accessor :temperature

        # :call-seq:
        #   kettle.brew(minutes: 3) -> cup
        #   brew { |progress| ... } -> cup
        #
        # Brews a cup.
        def brew(minutes: 3) = 1

        # Compares kettles.
        def <=>(other) = 0

        def self.each(&) = 1

        protected def history = []

        # :section: Deprecated

        # Use #brew.
        def make_tea = 1
      end

      # A cup.
      class Cup
      end
    end
  RUBY

  def self.store
    options = RDoc::Options.new
    RDoc::Store.new(options).tap do |store|
      RDoc::Parser::Ruby.new(store.add_file("lib/teapot.rb"), RUBY, options, RDoc::Stats.new(store, 0)).scan
      store.complete(:protected)
    end
  end

  def self.kettle = store.find_class_named("Teapot::Kettle")

  def self.method(name) = kettle.method_list.find { it.name == name }

  def self.attribute(name) = kettle.attributes.find { it.name == name }
end
