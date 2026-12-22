# frozen_string_literal: true

module RDoculous
  class Theme
    class Addresses < Data.define(:options, :look)
      def indexing(files)
        # RDoc gives an index without a main page canonical_root as its address.
        give(Page::MAIN) unless main_page?(files)
        yield
      ensure
        give("")
      end

      def added(page) = AddressedPage.new(page, look.address(page.path))

      private def main_page?(files) = files.any? { it.full_name == options.main_page }

      private def give(page) = (options.canonical_root = look.address(page))
    end
  end
end
