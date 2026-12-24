# frozen_string_literal: true

module RDoculous
  class Theme
    class Factory < Data.define(:theme, :look, :part)
      def new(store, options) = theme.new(store, for_generator(options), look, part)

      private def for_generator(options)
        # RDoc takes the address of an index without a main page from the
        # generator's options, and every other page's from the store's.
        options.dup.tap { it.canonical_root = look.address(Page::MAIN) }
      end
    end
  end
end
